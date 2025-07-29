# app/robot/model.py
from sqlalchemy import Column, Integer, String, Text, DateTime
from sqlalchemy import Column, Integer, String, Text, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from datetime import datetime
from app.database.session import Base

class RobotItem(Base):
  __tablename__ = "robot_items"

  id = Column(Integer, primary_key=True, index=True)
  category = Column(String(50), nullable=False)
  subcategory_big = Column(String(50))
  subcategory_small = Column(String(50))
  color = Column(String(20))
  image_url = Column(Text, nullable=False)
  slot_id = Column(Integer, ForeignKey("slots.slot_id"))
  status = Column(String(20),default="등록")
  found_location = Column(String(50))
  registered_time = Column(DateTime, default=datetime.utcnow)

  # 관계
  matchedLostReport = relationship("Item", back_populates="matchedRobotItem", uselist=False)
  retrievalLogs = relationship("RetrievalLog", back_populates="item")
  slot = relationship("Slot", back_populates="items")