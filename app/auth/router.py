# app/auth/router.py

from fastapi import APIRouter, Depends, HTTPException, Body
from fastapi.responses import RedirectResponse
from sqlalchemy.orm import Session
from app.auth.utils import verifyPassword, createAccessToken,createRefreshToken,getKakaoToken,getKakaoUserInfo
from app.database.session import getDb
from app.user import models as userModels
from app.user import schemas as userSchemas
from jose import jwt, JWTError
from dotenv import load_dotenv
import os

router = APIRouter(
  prefix="/auth",
  tags=["Auth"]
)

# 카카오 로그인
@router.get("/kakao/login")
def kakao_login():
    KAKAO_CLIENT_ID = os.getenv("KAKAO_CLIENT_ID")
    KAKAO_REDIRECT_URI = os.getenv("KAKAO_REDIRECT_URI")
    kakao_auth_url = (
        "https://kauth.kakao.com/oauth/authorize"
        f"?client_id={KAKAO_CLIENT_ID}"
        f"&redirect_uri={KAKAO_REDIRECT_URI}"
        "&response_type=code"
    )
    return RedirectResponse(url=kakao_auth_url)
    
@router.get("/kakao/callback")
def kakao_callback(code: str, db: Session = Depends(getDb)):
    kakao_token = getKakaoToken(code)
    if not kakao_token:
        raise HTTPException(400, detail="카카오 토큰 실패")

    user_info = getKakaoUserInfo(kakao_token)
    kakao_id = str(user_info["id"])

    user = db.query(userModels.User).filter(userModels.User.kakao_id == kakao_id).first()
    # if not user:
    #     user = userModels.User(kakao_id=kakao_id)
    #     db.add(user)
    #     db.commit()
    #     db.refresh(user)
    if not user:
      user = userModels.User(
          username=f"kakao_{kakao_id}",
          password="kakao_user",  # 해시 안 해도 됨
          contact="kakao@user.com",
          kakao_id=kakao_id
      )
      db.add(user)
      db.commit()
      db.refresh(user)


    access_token = createAccessToken({"sub": str(user.id)})
    refresh_token = createRefreshToken({"sub": str(user.id)})

    user.refresh_token = refresh_token
    db.commit()

    return {"access_token": access_token, "refresh_token": refresh_token}


SECRET_KEY = os.getenv("JWT_SECRET_KEY")
ALGORITHM = os.getenv("JWT_ALGORITHM")

@router.post("/auth/refresh")
def refresh_token(refresh_token: str = Body(...), db: Session = Depends(getDb)):
    try:
        payload = jwt.decode(refresh_token, SECRET_KEY, algorithms=[ALGORITHM])
        user_id = payload.get("sub")
        if not user_id:
            raise HTTPException(status_code=401, detail="유효하지 않은 리프레시 토큰")

        user = db.query(userModels.User).filter(userModels.User.id == int(user_id)).first()
        if not user or user.refresh_token != refresh_token:
            raise HTTPException(status_code=401, detail="리프레시 토큰이 일치하지 않음")

        new_access_token = createAccessToken({"sub": str(user.id)})
        return {"access_token": new_access_token}

    except JWTError:
        raise HTTPException(status_code=401, detail="리프레시 토큰 만료 또는 오류")
    

@router.post("/api/v1/user/login")
def login(userLogin: userSchemas.UserLogin, db: Session = Depends(getDb)):
  user = db.query(userModels.User).filter(userModels.User.username == userLogin.username).first()
  if not user or not verifyPassword(userLogin.password, user.password):
    raise HTTPException(status_code=400, detail="아이디 또는 비밀번호가 일치하지 않습니다.")
  
  # token = createAccessToken(data={"sub": user.id})
  token = createAccessToken(data={"sub": str(user.id)})  #  문자열로 통일

  return {"access_token": token, "token_type": "bearer"}

@router.post("/api/v1/user/logout")
def logout():
  return {"message": "클라이언트에서 토큰 삭제 필요 (서버 상태 저장 없음)"}
