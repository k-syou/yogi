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
    await manager.connect_front(ws)
    try:
        while True:
            # fronts currently only receive
            await ws.receive_text()
    except WebSocketDisconnect:
        manager.disconnect_front(ws)
