# main.py

# 아래 코드는 지금처럼 상단에 둬야 env가 필요한 때에 올바르게 불러와짐 
from dotenv import load_dotenv
from pathlib import Path
import os
# main.py 최상단
env_path = Path(__file__).resolve().parent.parent / ".env"
load_dotenv(dotenv_path=env_path)

from fastapi import FastAPI
from starlette.middleware.sessions import SessionMiddleware
from app.auth.router import router as authRouter
from app.user.router import router as userRouter
from app.lost_reports.router import router as lostReportRouter
from app.items.router import router as itemRouter
from app.database.init_db import initDb
from app.admin import router as adminRouter
from app.recommend_search.router import router as recommendSearchRouter
from app.color.router import router as colorRouter
from app.category.router import router as categoryRouter
from app.detection.router import router as detectionRouter
from app.websocket.router import router as websocketRouter
from app.verify.router import router as verifyRouter
from app.idcard.router import router as idcardRouter
from app.upload.router import router as uploadRouter
from app.control.router import router as controlRouter
from app.hardware.router import router as hardwareRouter

app = FastAPI()

@app.get("/")
def health_check():
    return {"status": "ok"}

# DB 초기화.
initDb()

app.add_middleware(SessionMiddleware, secret_key=os.getenv("SESSION_SECRET_KEY", "secret"))

# 라우터 등록
app.include_router(authRouter)
app.include_router(userRouter)
app.include_router(lostReportRouter)
app.include_router(itemRouter)
app.include_router(adminRouter.router)
app.include_router(recommendSearchRouter)
app.include_router(colorRouter)
app.include_router(categoryRouter)
app.include_router(detectionRouter)
app.include_router(verifyRouter)
app.include_router(idcardRouter)
app.include_router(uploadRouter)
app.include_router(controlRouter)
app.include_router(websocketRouter)
app.include_router(hardwareRouter)