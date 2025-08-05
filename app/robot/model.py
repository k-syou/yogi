# app/robot/model.py
from sqlalchemy import Column, Integer, String, Text, Date, ForeignKey, JSON
from sqlalchemy.orm import relationship
from datetime import datetime
from app.database.session import Base
from app.matched_items.connection import lost_report_item_connection
from app.color.model import Color
from app.robot_number.model import RobotNumber
from app.category.model import Category 

class Items(Base):
  __tablename__ = "items"

  id = Column(Integer, primary_key=True, index=True)
  title = Column(String)
  category = Column(String(50), nullable=True)
  color = Column(String(20))
  image_url = Column(Text, nullable=False)
  slot_id = Column(Integer, ForeignKey("slots.slot_id"))
  status = Column(String(20),default="등록")
  found_location = Column(String(50))
  registered_time = Column(Date, default=datetime.utcnow().date)
  robot_number = Column(Integer)
  extra_info = Column(String)
  colorId = Column(Integer, ForeignKey("colors.id"))  # 색상 외래키
  robotNumberId = Column(Integer, ForeignKey("robot_numbers.id"))  # 외래키
  categoryId = Column(Integer, ForeignKey("categories.id"))

  # 관계
  matchedReports = relationship("LostReports", secondary=lost_report_item_connection, back_populates="matchedItems")
  retrievalLogs = relationship("RetrievalLog", back_populates="item")
  slot = relationship("Slot", back_populates="item")
  color = relationship("Color")
  category_rel = relationship("Category",backref="items")

# 하드웨어에서 받아올 것
class RobotLocation(Base):
  __tablename__="robot_locations"
  
  id = Column(Integer, primary_key=True, index=True)
  robot_id = Column(String, nullable=False)
  current_location = Column(String, nullable=False) # 예) A-스팟
  arrival_estimates  = Column(JSON, nullable=False) # 예) {"A":"12:00", "B":"12:05", "C":"12:10"}
  