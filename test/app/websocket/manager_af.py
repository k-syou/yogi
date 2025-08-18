# app/websocket/manager.py

import asyncio
import json
import uuid
from typing import Dict, Set, Optional
from fastapi import WebSocket

class WSManager:
    def __init__(self):
        self.hardware: Dict[str, WebSocket] = {}
        self.fronts: Set[WebSocket] = set()
        self.pending: Dict[str, asyncio.Future] = {}
        # === 추가: user_id -> WebSocket 매핑 ===
        self.front_by_user: Dict[int, WebSocket] = {}

    # ---- connection management ----
    async def connect_hardware(self, device_id: str, ws: WebSocket):
        await ws.accept()
        self.hardware[device_id] = ws
        await self.broadcast_front({"type": "hw_online", "device_id": device_id})

    def disconnect_hardware(self, ws: WebSocket):
        for k, v in list(self.hardware.items()):
            if v is ws:
                del self.hardware[k]
                break

    async def connect_front(self, ws: WebSocket):
        await ws.accept()
        self.fronts.add(ws)

    def disconnect_front(self, ws: WebSocket):
        if ws in self.fronts:
            self.fronts.remove(ws)
        # === 추가: user 매핑에서도 제거 ===
        for uid, sock in list(self.front_by_user.items()):
            if sock is ws:
                del self.front_by_user[uid]
                break

    # === 추가: 프론트 소켓에 user_id 바인딩 ===
    def set_front_user(self, ws: WebSocket, user_id: int):
        self.front_by_user[user_id] = ws

    # ---- messaging ----
    def _make_req_id(self) -> str:
        return uuid.uuid4().hex

    async def send_command_and_wait(self, device_id: str, payload: dict, timeout: float = 20.0) -> dict:
        ws = self.hardware.get(device_id)
        if not ws:
            raise RuntimeError(f"hardware {device_id} not connected")

        req_id = payload.get("req_id") or self._make_req_id()
        payload["req_id"] = req_id

        fut = asyncio.get_event_loop().create_future()
        self.pending[req_id] = fut

        await ws.send_text(json.dumps(payload))
        try:
            res = await asyncio.wait_for(fut, timeout=timeout)
            return res
        finally:
            self.pending.pop(req_id, None)

    async def broadcast_front(self, payload: dict):
        data = json.dumps(payload, ensure_ascii=False)
        to_remove = []
        for ws in self.fronts:
            try:
                await ws.send_text(data)
            except Exception:
                to_remove.append(ws)
        for ws in to_remove:
            self.disconnect_front(ws)

    # === 추가: 특정 user_id에게만 보냄. 없으면 broadcast로 폴백 ===
    async def emit_front(self, user_id: int, payload: dict):
        ws = self.front_by_user.get(user_id)
        if ws:
            await ws.send_text(json.dumps(payload, ensure_ascii=False))
        else:
            await self.broadcast_front(payload)

    # ---- incoming message router ----
    async def handle_incoming(self, ws: WebSocket, text: str):
        try:
            msg = json.loads(text)
        except Exception:
            return

        req_id = msg.get("req_id")
        if req_id and req_id in self.pending:
            fut = self.pending.get(req_id)
            if fut and not fut.done():
                fut.set_result(msg)
            return

        mtype = msg.get("type")
        if mtype in {"captured", "opened", "locked", "hello", "error"}:
            await self.broadcast_front(msg)

manager = WSManager()

