from sqlalchemy import Column, Integer, String, Boolean, DateTime
from sqlalchemy.orm import relationship
from datetime import datetime
from app.database.session import Base

class Slot(Base):
  __tablename__ = "slots"

  slot_id = Column(Integer, primary_key=True, index=True)
  location_description = Column(String(100))
  is_available = Column(Boolean, default=True)
  last_used = Column(DateTime, default=datetime.utcnow)

  # 관계
  items = relationship("RobotItem", back_populates="slot")
