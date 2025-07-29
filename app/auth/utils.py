# app/auth/auth_utils.py

from passlib.context import CryptContext
from jose import jwt, JWTError
from datetime import datetime, timedelta
from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
import requests, os
from dotenv import load_dotenv


##dd
load_dotenv()

KAKAO_TOKEN_URL = "https://kauth.kakao.com/oauth/token"
KAKAO_USER_INFO_URL = "https://kapi.kakao.com/v2/user/me"

SECRET_KEY = os.getenv("JWT_SECRET_KEY")
ALGORITHM = os.getenv("JWT_ALGORITHM")

def getKakaoToken(code: str) -> str:
    data = {
        "grant_type": "authorization_code",
        "client_id": os.getenv("KAKAO_CLIENT_ID"),
        "redirect_uri": os.getenv("KAKAO_REDIRECT_URI"),
        "client_secret": os.getenv("KAKAO_CLIENT_SECRET"),
        "code": code
    }
    headers = {"Content-type": "application/x-www-form-urlencoded;charset=utf-8"}
    res = requests.post(KAKAO_TOKEN_URL, data=data, headers=headers)
    print("token:", res.json())
    return res.json().get("access_token")

def getKakaoUserInfo(token: str) -> dict:
    headers = {"Authorization": f"Bearer {token}"}
    res = requests.get(KAKAO_USER_INFO_URL, headers=headers)
    return res.json()


pwdContext = CryptContext(schemes=["bcrypt"], deprecated="auto")
oauth2Scheme = HTTPBearer()

def hashPassword(password: str) -> str:
  return pwdContext.hash(password)

def verifyPassword(plainPassword: str, hashedPassword: str) -> bool:
  return pwdContext.verify(plainPassword, hashedPassword)

def createAccessToken(data: dict, expires_minutes: int = 0.5):
  print("SECRET_KEY1:", SECRET_KEY)
  toEncode = data.copy()
  expire = datetime.utcnow() + timedelta(minutes=expires_minutes)
  toEncode.update({"exp": expire})
  return jwt.encode(toEncode, SECRET_KEY, algorithm=ALGORITHM)

def getCurrentUser(token: HTTPAuthorizationCredentials = Depends(oauth2Scheme)):
  print("SECRET_KEY2:", SECRET_KEY)
  try:
    print("token:", token.credentials)
    payload = jwt.decode(token.credentials, SECRET_KEY, algorithms=[ALGORITHM])
    print("payload:", payload)

    userId = payload.get("sub")  # ex: A105
    if userId is None:
      raise HTTPException(status_code=401, detail="no info")
    return userId
  except JWTError:
    raise HTTPException(status_code=401, detail="no valid")

#  
def createRefreshToken(data: dict, expires_minutes: int = 60 * 24 * 7):
    to_encode = data.copy()
    expire = datetime.utcnow() + timedelta(minutes=expires_minutes)
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)