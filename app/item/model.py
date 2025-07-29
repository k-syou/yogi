# app/item/model.py

from sqlalchemy import Column, Integer, String, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from datetime import datetime
from app.database.session import Base

# 💡 'User' 관계 선언 방지용 처리
try:
  from app.user.models import User
except:
  User = None

class Item(Base):
  __tablename__ = "items"

  id = Column(Integer, primary_key=True, index=True)
  title = Column(String, nullable=False)
  category = Column(String, nullable=False)
  status = Column(String, default="등록")
  createdAt = Column(DateTime, default=datetime.utcnow)
  
  robotId = Column(String)
  userId = Column(Integer, ForeignKey("users.id"))
  claimerId = Column(Integer, nullable=True)
  matched_item_id = Column(Integer, ForeignKey("robot_items.id"), nullable=True)
  
  user = relationship("User", back_populates="lostReports")
  matchedRobotItem = relationship("RobotItem", back_populates="matchedLostReport", uselist=False)