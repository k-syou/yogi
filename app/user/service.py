# app/user/service.py

from sqlalchemy.orm import Session
from app.user.models import User
from app.user.schema import UserCreate
from app.auth.utils import hashPassword

def createUser(userCreate: UserCreate, db: Session):
  # 중복 확인
  if db.query(User).filter(User.username == userCreate.username).first():
    return None

  newUser = User(
    username=userCreate.username,
    password=hashPassword(userCreate.password),
    contact=userCreate.contact
  )
  db.add(newUser)
  db.commit()
  db.refresh(newUser)
  return newUser

def deleteUser(userId: int, db: Session):
  user = db.query(User).filter(User.id == userId).first()
  if user:
    db.delete(user)
    db.commit()
    return True
  return False

def getAllUsers(db: Session):
  return db.query(User).all()