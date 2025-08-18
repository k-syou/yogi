from fastapi import APIRouter, HTTPException
from app.websocket.manager import manager
from app.models.schema import FaceOpenRequest, FaceOpenResponse
from app.services.s3 import get_latest_capture_for_user, s3_url
from app.services.verify import get_registered_idcard_url, verify_faces

router = APIRouter(prefix="/api", tags=["Hardware Orchestration"])

# Command code mapping (for hardware firmware compatibility)
CMD_CODE = {"open": 2, "lock": 3, "face": 4}

@router.post("/face", response_model=FaceOpenResponse)
async def start_face_open(req: FaceOpenRequest):
    device_id = req.device_id
    user_name = (req.user_name or "testuser").strip()

    # 1) Tell hardware to start face capture (camera on + save to S3)
    #    We require hardware to reply with: {"type":"captured", "req_id":..., "filename":"user_name_...png"}
    try:
        hw_reply = await manager.send_command_and_wait(
            device_id,
            {
                "cmd": "face",
                "code": CMD_CODE["face"],
                "user": user_name,
                # Optionally pass a suggested filename stem (firmware can ignore)
                "suggest": f"{user_name}_",
            },
            timeout=30.0,
        )
    except Exception as e:
        raise HTTPException(status_code=504, detail=f"hardware not responding: {e}")

    if hw_reply.get("type") != "captured":
        raise HTTPException(status_code=502, detail=f"unexpected hw reply: {hw_reply}")

    captured_filename = hw_reply.get("filename")
    if not captured_filename:
        # Fallback: list S3 by prefix and pick most recent
        latest = get_latest_capture_for_user(user_name, req.s3_prefix or "face/")
        if not latest:
            raise HTTPException(status_code=404, detail="no capture found in S3")
        captured_url = latest["url"]
        captured_filename = latest["key"].split("/")[-1]
    else:
        # If firmware sends a relative key, build full URL; if full URL, use it
        if captured_filename.startswith("http://") or captured_filename.startswith("https://"):
            captured_url = captured_filename
        else:
            # Assume stored under faces/
            captured_url = s3_url(f"face/{captured_filename}")

    # 2) Verify face against registered ID card
    registered_url = get_registered_idcard_url(user_name)
    is_match, score = await verify_faces(registered_url, captured_url)

    if not is_match:
        # Optionally notify front
        await manager.broadcast_front({
            "type": "verify_failed",
            "user": user_name,
            "captured": captured_filename,
        })
        return FaceOpenResponse(ok=False, step="verify", captured_filename=captured_filename, captured_url=captured_url, reason="face not matched")

    # 3) On success, send OPEN command to hardware and wait for ack
    try:
        open_reply = await manager.send_command_and_wait(
            device_id,
            {
                "cmd": "open",
                "code": CMD_CODE["open"],
            },
            timeout=10.0,
        )
    except Exception as e:
        raise HTTPException(status_code=504, detail=f"open timeout: {e}")

    if open_reply.get("type") != "opened" or not open_reply.get("ok", False):
        raise HTTPException(status_code=502, detail=f"open failed: {open_reply}")

    await manager.broadcast_front({
        "type": "opened",
        "user": user_name,
        "captured": captured_filename,
        "score": score,
    })

    return FaceOpenResponse(ok=True, step="opened", captured_filename=captured_filename, captured_url=captured_url)

