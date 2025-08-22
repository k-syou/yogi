from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from app.websocket.manager import manager

router = APIRouter(prefix="/ws", tags=["WebSocket"])
connected_clients = manager.hardware

@router.websocket("/{device_id}")
async def hardware_socket(ws: WebSocket, device_id: str):
    await manager.connect_hardware(device_id, ws)
    try:
        while True:
            text = await ws.receive_text()
            await manager.handle_incoming(ws, text)
    except WebSocketDisconnect:
        manager.disconnect_hardware(ws)


@router.websocket("/front")
async def front_socket(ws: WebSocket):
    # ▼ 추가: 쿼리에서 uid 받아서 user_id 바인딩
    uid_q = ws.query_params.get("uid")
    user_id = int(uid_q) if uid_q and uid_q.isdigit() else None

    await manager.connect_front(ws)
    if user_id is not None:
        manager.set_front_user(ws, user_id)  # ← manager에 앞서 추가했던 함수

    try:
        while True:
            # 필요 시 첫 메시지로 바인딩 받고 싶으면 여기서 처리해도 됨
            await ws.receive_text()
    except WebSocketDisconnect:
        manager.disconnect_front(ws)
