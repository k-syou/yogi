# main.py

# 아래 코드는 지금처럼 상단에 둬야 env가 필요한 때에 올바르게 불러와짐 
from dotenv import load_dotenv
import os
env_path = os.path.join(os.path.dirname(__file__), '.env')
load_dotenv(dotenv_path=env_path)

from fastapi import FastAPI
from app.auth.router import router as authRouter
from app.user.router import router as userRouter
from app.item.router import router as itemRouter
from app.database.init_db import initDb
from app.admin import router as adminRouter
app = FastAPI()

@app.get("/")
def health_check():
    return {"status": "ok"}

# DB 초기화.
initDb()

# 라우터 등록
app.include_router(authRouter)
app.include_router(userRouter)
app.include_router(itemRouter)
app.include_router(adminRouter.router)
