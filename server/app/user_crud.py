from sqlalchemy.orm import Session
from . import models, schemas
from .auth_utils import hashPassword, verifyPassword

# 회원 생성
def createUser(db: Session, user: schemas.UserCreate):
  existing = db.query(models.User).filter(models.User.username == user.username).first()
  if existing:
    raise ValueError("이미 존재하는 사용자 이름입니다.")
  hashedPw = hashPassword(user.password)
  dbUser = models.User(
    username=user.username,
    password=hashedPw,
    contact=user.contact
  )
  db.add(dbUser)
  db.commit()
  db.refresh(dbUser)
  return dbUser

# 회원 단일 조회 (username 기준)
def getUserByUsername(db: Session, username: str):
  return db.query(models.User).filter(models.User.username == username).first()

# 회원 삭제 (비밀번호 일치 시)
def deleteUserByUsername(db: Session, username: str, password: str):
  user = getUserByUsername(db, username)
  if user and verifyPassword(password, user.password):
    db.delete(user)
    db.commit()
    return True
  return False
