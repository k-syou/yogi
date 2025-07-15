from pydantic import BaseModel, validator
from datetime import datetime
import re

# 회원가입 요청 스키마
class UserCreate(BaseModel):
  username: str
  password: str
  contact: str

  # 비밀번호 유효성 검사: 8자리 이상 + 특수문자 포함
  @validator("password")
  def validatePassword(cls, pw):
    if len(pw) < 8 or not re.search(r"[!@#$%^&*(),.?\":{}|<>]", pw):
      raise ValueError("비밀번호는 8자리 이상이고 특수문자를 포함해야 합니다.")
    return pw

# 로그인 요청 스키마
class LoginRequest(BaseModel):
  username: str
  password: str

# 회원 탈퇴 요청 스키마
class DeleteRequest(BaseModel):
  username: str
  password: str

# 회원 정보 응답 스키마
class UserResponse(BaseModel):
  userId: int
  username: str
  contact: str
  createdAt: datetime

  class Config:
    orm_mode = True  # SQLAlchemy 모델 자동 변환 허용

# JWT 토큰 응답 스키마
class TokenResponse(BaseModel):
  access_token: str
  token_type: str = "bearer"
