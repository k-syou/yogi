from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from fastapi.openapi.utils import get_openapi
from sqlalchemy.orm import Session
from jose import JWTError, jwt

from . import models, schemas, user_crud
from .database import engine, SessionLocal, Base
from .auth_utils import generateAccessToken, verifyPassword, SECRET_KEY, ALGORITHM

# DB 테이블 생성
Base.metadata.create_all(bind=engine)

app = FastAPI()
security = HTTPBearer()  # JWT 보안 스키마

# DB 세션 주입
def getDb():
  db = SessionLocal()
  try:
    yield db
  finally:
    db.close()

# JWT 토큰 검증 → 사용자 ID 추출
def getCurrentUser(credentials: HTTPAuthorizationCredentials = Depends(security)):
  try:
    token = credentials.credentials
    payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
    userId = payload.get("sub")
    if userId is None:
      raise HTTPException(status_code=401, detail="토큰이 유효하지 않습니다.")
    return int(userId)
  except JWTError:
    raise HTTPException(status_code=401, detail="토큰이 유효하지 않습니다.")

# 회원가입 API
@app.post("/users", response_model=schemas.UserResponse)
def createUser(user: schemas.UserCreate, db: Session = Depends(getDb)):
  try:
    return user_crud.createUser(db, user)
  except ValueError as e:
    raise HTTPException(status_code=400, detail=str(e))

# 로그인 API
@app.post("/login", response_model=schemas.TokenResponse)
def loginUser(request: schemas.LoginRequest, db: Session = Depends(getDb)):
  user = user_crud.getUserByUsername(db, request.username)
  if not user or not verifyPassword(request.password, user.password):
    raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED,
                        detail="아이디 또는 비밀번호가 일치하지 않습니다.")
  accessToken = generateAccessToken(data={"sub": str(user.userId)})
  return {"access_token": accessToken, "token_type": "bearer"}

# 로그아웃 (서버단 처리 없음)
@app.post("/logout")
def logoutUser():
  return {"message": "로그아웃 되었습니다. 클라이언트에서 토큰을 삭제해주세요."}

# 회원 탈퇴 API
@app.delete("/users", status_code=200)
def deleteUser(request: schemas.DeleteRequest, db: Session = Depends(getDb)):
  success = user_crud.deleteUserByUsername(db, request.username, request.password)
  if not success:
    raise HTTPException(status_code=401, detail="아이디 또는 비밀번호가 일치하지 않습니다.")
  return {"message": "회원 탈퇴가 완료되었습니다."}

# Swagger Authorize 버튼 활성화
def customOpenapi():
  if app.openapi_schema:
    return app.openapi_schema
  openapiSchema = get_openapi(
    title="FastAPI",
    version="1.0.0",
    description="JWT 기반 회원 인증 API",
    routes=app.routes,
  )
  openapiSchema["components"]["securitySchemes"] = {
    "BearerAuth": {
      "type": "http",
      "scheme": "bearer",
      "bearerFormat": "JWT"
    }
  }
  for path in openapiSchema["paths"].values():
    for method in path.values():
      method["security"] = [{"BearerAuth": []}]
  app.openapi_schema = openapiSchema
  return app.openapi_schema

app.openapi = customOpenapi
