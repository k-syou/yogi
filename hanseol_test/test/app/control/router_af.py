# app/control/router.py
from fastapi import APIRouter, Form
from fastapi.responses import JSONResponse
from app.websocket.manager import manager
from app.services.s3 import s3_url, get_latest_capture_for_user
from app.services.verify import get_registered_idcard_url, verify_faces

router = APIRouter(tags=["Control"])

@router.post("/command/face-open")
async def face_then_open(
    device_id: str = Form(...),
    user_name: str = Form("testuser"),
    user_id: int = Form(...),   # ★ 추가
    item_id: int = Form(...),   # ★ 추가
):
    cap = await manager.send_command_and_wait(
        device_id,
        {"payload": {"cmd": "face", "code": 4, "user": user_name, "suggest": f"{user_name}_"}},
        timeout=30.0
    )
    if cap.get("type") != "captured":
        return JSONResponse(status_code=502, content={"ok": False, "reason": f"unexpected: {cap}"})

    fn = cap.get("filename")
    if fn:
        captured_url = fn if fn.startswith(("http://", "https://")) else s3_url(f"selfie/{fn}")
    else:
        latest = get_latest_capture_for_user(user_name, "selfie/")
        if not latest:
            return JSONResponse(status_code=404, content={"ok": False, "reason": "no capture in S3"})
        captured_url = latest["url"]

    reg_url = get_registered_idcard_url(user_name)
    is_match, score = await verify_faces(reg_url, captured_url)
    if not is_match:
        # (원하면 실패도 프론트에 알림)
        # await manager.emit_front(user_id, {"type":"pickup.auth_failed","item_id":item_id,"device_id":device_id,"score":score})
        return JSONResponse(status_code=401, content={"ok": False, "step": "verify", "score": score})

    opened = await manager.send_command_and_wait(
        device_id,
        {"payload": {"cmd": "open", "code": 2}},
        timeout=10.0
    )
    if not (opened.get("type") == "opened" and opened.get("ok", False)):
        return JSONResponse(status_code=502, content={"ok": False, "reason": f"open failed: {opened}"})

    # ★ 인증성공/개방 → 프론트로 이벤트
    await manager.emit_front(user_id, {
        "type": "pickup.auth_ok",
        "item_id": item_id,
        "device_id": device_id,
        "captured_url": captured_url,
        "score": score,
        "message": "본인확인 완료! 문이 열렸어요. 꺼낸 뒤 '네 가져갈게요'를 눌러주세요."
    })

    return {"ok": True, "captured_url": captured_url, "score": score}

@router.post("/command/lock")
async def lock(
    device_id: str = Form(...),
    user_id: int = Form(...),   # ★ 추가
    item_id: int = Form(...),   # ★ 추가
):
    locked = await manager.send_command_and_wait(
        device_id,
        {"payload": {"cmd": "lock", "code": 3}},
        timeout=10.0
    )
    if not (locked.get("type") == "locked" and locked.get("ok", False)):
        return JSONResponse(status_code=502, content={"ok": False, "reason": f"lock failed: {locked}"})

    # ★ 잠금 성공 → 프론트 완료 이벤트
    await manager.emit_front(user_id, {
        "type": "pickup.completed",
        "item_id": item_id,
        "device_id": device_id,
        "message": "수령 완료! 잠금되었습니다."
    })
    return {"ok": True}

