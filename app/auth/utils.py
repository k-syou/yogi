# app/auth/auth_utils.py

from passlib.context import CryptContext
from jose import jwt, JWTError
from datetime import datetime, timedelta
from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
SECRET_KEY = "your_secret_key"
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60

pwdContext = CryptContext(schemes=["bcrypt"], deprecated="auto")
oauth2Scheme = HTTPBearer()

def hashPassword(password: str) -> str:
  return pwdContext.hash(password)

def verifyPassword(plainPassword: str, hashedPassword: str) -> bool:
  return pwdContext.verify(plainPassword, hashedPassword)

def createAccessToken(data: dict, expiresDelta: timedelta = timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)):
  toEncode = data.copy()
  expire = datetime.utcnow() + expiresDelta
  toEncode.update({"exp": expire})
  return jwt.encode(toEncode, SECRET_KEY, algorithm=ALGORITHM)

def getCurrentUser(token: HTTPAuthorizationCredentials = Depends(oauth2Scheme)):
  try:
    print("🔑 토큰:", token.credentials)
    payload = jwt.decode(token.credentials, SECRET_KEY, algorithms=[ALGORITHM])
    print("📦 payload:", payload)

    userId = payload.get("sub")  # ex: A105
    if userId is None:
      raise HTTPException(status_code=401, detail="토큰에서 사용자 정보를 확인할 수 없습니다.")
    return userId
  except JWTError:
    raise HTTPException(status_code=401, detail="유효하지 않은 토큰입니다.")
