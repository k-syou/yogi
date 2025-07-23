# app/auth/router.py

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.auth.utils import verifyPassword, createAccessToken
from app.database.session import getDb
from app.user import models as userModels
from app.user import schemas as userSchemas

router = APIRouter(
  prefix="/auth",
  tags=["Auth"]
)

@router.post("/api/v1/user/login")
def login(userLogin: userSchemas.UserLogin, db: Session = Depends(getDb)):
  user = db.query(userModels.User).filter(userModels.User.username == userLogin.username).first()
  if not user or not verifyPassword(userLogin.password, user.password):
    raise HTTPException(status_code=400, detail="아이디 또는 비밀번호가 일치하지 않습니다.")
  
  # token = createAccessToken(data={"sub": user.id})
  token = createAccessToken(data={"sub": str(user.id)})  # ✅ 문자열로 통일

  return {"access_token": token, "token_type": "bearer"}

@router.post("/api/v1/user/logout")
def logout():
  return {"message": "클라이언트에서 토큰 삭제 필요 (서버 상태 저장 없음)"}
