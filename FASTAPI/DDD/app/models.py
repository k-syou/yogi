from sqlalchemy import Column, Integer, String, TIMESTAMP
from datetime import datetime
from .database import Base

# 회원 테이블 구조 정의
class User(Base):
  __tablename__ = "users"

  userId = Column("user_id", Integer, primary_key=True, index=True)
  username = Column(String(50), unique=True, nullable=False)
  password = Column(String(200), nullable=False)
  contact = Column(String(50))
  createdAt = Column("created_at", TIMESTAMP, default=datetime.utcnow)
