# main.py
from fastapi import FastAPI
from app.auth.router import router as authRouter
from app.user.router import router as userRouter
from app.item.router import router as itemRouter
from app.database.init_db import initDb
from app.admin import router as adminRouter
app = FastAPI()

# DB 초기화.
initDb()

# 라우터 등록
app.include_router(authRouter)
app.include_router(userRouter)
app.include_router(itemRouter)
app.include_router(adminRouter.router)
