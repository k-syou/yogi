from passlib.context import CryptContext
from jose import jwt
from datetime import datetime, timedelta

# 비밀번호 해싱 알고리즘 설정 (bcrypt 사용)
pwdContext = CryptContext(schemes=["bcrypt"], deprecated="auto")

# JWT 토큰 설정
SECRET_KEY = "mysecretkey"
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60

# 비밀번호 해시화 함수
def hashPassword(password: str):
  return pwdContext.hash(password)

# 비밀번호 검증 함수
def verifyPassword(plainPassword: str, hashedPassword: str):
  return pwdContext.verify(plainPassword, hashedPassword)

# JWT 액세스 토큰 생성 함수
def generateAccessToken(data: dict):
  toEncode = data.copy()
  expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
  toEncode.update({"exp": expire})
  return jwt.encode(toEncode, SECRET_KEY, algorithm=ALGORITHM)
