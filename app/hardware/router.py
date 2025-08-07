# app/hardware/router.py

# 1 : 백엔드가 하드웨어에게 1을 보내면 본인인증을 위한 촬영이 진행되게함
# 2 : 하드웨어가 2를 보내면 앱 화면에 축하 모달창이 뜸

from fastapi import APIRouter, Depends, HTTPException, Body
from sqlalchemy.orm import Session
from app.database.session import getDb
from app.all_response import ResponseEnvelope
from app.hardware.service import triggerCapture
from fastapi import APIRouter, WebSocket
from app.hardware.broadcast import manager
from app.hardware.schema import SignalRequest

router = APIRouter(prefix="/api/v1/hardware", tags=["Hardware"])

# 요기에게 촬영 요청하기
# 프론트 엔드가 버튼을 클릭하면
# fetch("http://백엔드서버주소:포트/send-signal", { method: "POST" });를 통해 버튼을 클릭했다고 알려줌
# 그럼 벡엔드는 그걸 받아서 하드웨어에게 1을 주면서 촬영을 해달라고 요청

@router.post(
    "/camera",
    response_model=ResponseEnvelope[dict],
    summary="하드웨어 촬영 요청"
)
def postCapture(db: Session = Depends(getDb)):
    # 요청이 들어오면 무조건 1 신호를 보냄
    triggerCapture(db)
    return ResponseEnvelope(
        status="success",
        data={},
        message="하드웨어 촬영 신호(=1)을 보냈습니다."
    )



# 물건을 수령하여 하드웨어에서 서랍이 비었다는 것을 알고 수령을 마무리지으라는 신호를 보내면 앱에서는 축하 모달창이 뜸
@router.websocket("/ws/hardware")
async def hardware_ws(ws: WebSocket):
    await manager.connect(ws)
    try:
        while True:
            # 프론트는 메시지 보내지 않아도 되고, 
            # 단순히 연결 유지용으로 빈 루프
            await ws.receive_text()
    except:
        manager.disconnect(ws)
        


# 1. 하드웨어가 HTTP POST 로 { "signal": 2 } 바디를 전송
# 2. 백엔드 receive_signal 핸들러가 그 값을 받아서 로직 실행
# 3. 웹소켓으로 프론트에 이벤트 푸시

@router.post(
    "/signal",
    response_model=ResponseEnvelope[dict],
    summary="하드웨어 → 백엔드 신호 수신"
)
def receive_signal(
    payload: SignalRequest = Body(...),  # 이제 signal: int 가 schema 로 보임
    db: Session = Depends(getDb)
):
    sig = payload.get("signal")
    if sig != 2:
        raise HTTPException(400, "signal 값이 2가 아닙니다.")
    # 1) 필요하다면 DB에 로깅
    # 2) 연결된 모든 클라이언트에 푸시
    import asyncio
    asyncio.create_task(manager.broadcast({"type":"hardware","signal":2}))

    return ResponseEnvelope(
        status="success",
        data={},
        message="signal=2 수신, 프론트에 알림 보냈습니다."
    )