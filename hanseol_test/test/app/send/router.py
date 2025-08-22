from fastapi import APIRouter, HTTPException
from app.websocket.manager import manager

router = APIRouter(prefix="/send", tags=["Direct Send"])

@router.post("/{device_id}")
async def send_command(device_id: str, payload: dict):
    try:
        res = await manager.send_command_and_wait(device_id, payload, timeout=10.0)
        return {"ok": True, "response": res}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))