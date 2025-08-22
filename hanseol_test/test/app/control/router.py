# app/control/router.py
from fastapi import APIRouter, Form
from fastapi.responses import JSONResponse
from app.websocket.manager import manager
from app.services.s3 import s3_url, get_latest_capture_for_user
from app.services.verify import get_registered_idcard_url, verify_faces
from app.control.callbacks import notify_verified, notify_failed 

router = APIRouter(tags=["Control"])

'''
@router.post("/command/face-open")
async def face_then_open(
    device_id: str = Form(...),
    user_name: str = Form("testuser"),
    item_id : int = Form(...),
):
    # 1) 하드웨어 캡처 (네가 원한 payload 래핑 형태)
    cap = await manager.send_command_and_wait(
        device_id,
        {"payload": {"cmd": "face", "code": 4, "user": user_name, "suggest": f"{user_name}_"}},
        timeout=30.0
    )
    if cap.get("type") != "captured":
        return JSONResponse(status_code=502, content={"ok": False, "reason": f"unexpected: {cap}"})

    # 2) 캡처 URL (selfie/ 사용)
    fn = cap.get("filename")
    if fn:
        captured_url = fn if fn.startswith(("http://", "https://")) else s3_url(f"selfie/{fn}")
    else:
        latest = get_latest_capture_for_user(user_name, "selfie/")
        if not latest:
            return JSONResponse(status_code=404, content={"ok": False, "reason": "no capture in S3"})
        captured_url = latest["url"]

    # 3) Verify (서비스 함수 호출만)
    reg_url = get_registered_idcard_url(user_name)  # face/{user}_idface.jpg
    is_match, score = await verify_faces(reg_url, captured_url)
    if not is_match:
        await notify_failed(item_id, user_name, device_id)
        return JSONResponse(status_code=401, content={"ok": False, "step": "verify", "score": score})

    # 4) Open (payload 래핑)
    opened = await manager.send_command_and_wait(
        device_id,
        {"payload": {"cmd": "open", "code": 2}},
        timeout=60.0
    )
    if not (opened.get("type") == "opened" and opened.get("ok", False)):
        return JSONResponse(status_code=502, content={"ok": False, "reason": f"open failed: {opened}"})
    
    await notify_verified(item_id, user_name, device_id, score, captured_url)
    
    return {"ok": True, "captured_url": captured_url, "score": score}
'''

# server2
@router.post("/command/face-open")
async def face_then_open(
    device_id: str = Form(...),
    user_name: str = Form("testuser"),
    item_id : int = Form(...)
):
    # 1) capture
    cap = await manager.send_command_and_wait(
        device_id,
        {"payload": {"cmd": "face", "code": 4, "user": user_name, "suggest": f"{user_name}_"}},
        timeout=30.0
    )
    if cap.get("type") != "captured":
        return JSONResponse(status_code=502, content={
            "ok": False, "step": "capture", "reason": f"unexpected: {cap}"
        })

    # 2) captured_url 구성
    fn = cap.get("filename")
    if fn:
        captured_url = fn if fn.startswith(("http://", "https://")) else s3_url(f"selfie/{fn}")
    else:
        latest = get_latest_capture_for_user(user_name, "selfie/")
        if not latest:
            return JSONResponse(status_code=404, content={
                "ok": False, "step": "capture", "reason": "no capture in S3"
            })
        captured_url = latest["url"]

    # 3) verify
    reg_url = get_registered_idcard_url(user_name)
    is_match, score = await verify_faces(reg_url, captured_url)
    if not is_match:
        # (선택) 내부 브로드캐스트가 필요하면 유지
        # await notify_failed(item_id, user_name, device_id)
        return JSONResponse(status_code=401, content={
            "ok": False, "step": "verify", "status": "failed",
            "item_id": item_id, "user_name": user_name,
            "device_id": device_id, "score": score, "captured_url": captured_url
        })

    # 4) open
    opened = await manager.send_command_and_wait(
        device_id, {"payload": {"cmd": "open", "code": 2}}, timeout=60.0
    )
    if not (opened.get("type") == "opened" and opened.get("ok", False)):
        return JSONResponse(status_code=502, content={
            "ok": False, "step": "open", "reason": f"open failed: {opened}",
            "item_id": item_id, "user_name": user_name, "device_id": device_id
        })

    result = {
        "status": "verified",
        "item_id": item_id,
        "user_name": user_name,
        "device_id": device_id,
        "score": float(score) if score is not None else None,
        "captured_url": captured_url,
    }

    # (선택) WS/내부 구독자 알림이 필요하면 유지
    # await notify_verified(item_id, user_name, device_id, score, captured_url)

    return {"ok": True, "result": result}


@router.post("/command/lock")
async def lock(
    device_id: str = Form(...),
):
    locked = await manager.send_command_and_wait(
        device_id,
        {"payload": {"cmd": "lock", "code": 3}},
        timeout=10.0
    )
    if not (locked.get("type") == "locked" and locked.get("ok", False)):
        return JSONResponse(status_code=502, content={"ok": False, "reason": f"lock failed: {locked}"})

    return {"ok": True}
