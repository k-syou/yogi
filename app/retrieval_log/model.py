from sqlalchemy import Column, Integer, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from datetime import datetime
from app.database.session import Base

class RetrievalLog(Base):
  __tablename__ = "retrieval_logs"

  log_id = Column(Integer, primary_key=True, index=True)
  user_id = Column(Integer, ForeignKey("users.id"))
  idcard_id = Column(Integer, ForeignKey("id_cards.idcard_id"))
  item_id = Column(Integer, ForeignKey("robot_items.id"))  # 수령 대상: 로봇이 등록한 실제 아이템

  retrieved_time = Column(DateTime, default=datetime.utcnow)

  # 관계
  user = relationship("User", back_populates="retrievalLogs")
  idCard = relationship("IDCard", back_populates="retrievalLogs")
  item = relationship("RobotItem", back_populates="retrievalLogs")
