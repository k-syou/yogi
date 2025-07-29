# app/user/models.py

from sqlalchemy import Column, Integer, String, DateTime, Boolean
from sqlalchemy.orm import relationship
from datetime import datetime
from app.database.session import Base

class User(Base):
  __tablename__ = "users"

  id = Column(Integer, primary_key=True, index=True)
  username = Column(String, unique=True, nullable=False, index=True)
  password = Column(String, nullable=False)
  contact = Column(String, nullable=False)
  is_admin = Column(Boolean, default=False)
  createdAt = Column(DateTime, default=datetime.utcnow)

  kakao_id = Column(String, unique=True, nullable=True)
  refresh_token = Column(String, nullable=True)

  lostReports = relationship("Item", back_populates="user")
  idCards = relationship("IDCard", back_populates="user")
  retrievalLogs = relationship("RetrievalLog", back_populates="user")