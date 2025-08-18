from sqlalchemy import Column, Integer, String, Text, DateTime, ForeignKey, JSON
from sqlalchemy.orm import relationship
from datetime import datetime
from app.database.session import Base

class IDCard(Base):
  __tablename__ = "id_cards"

  idcard_id = Column(Integer, primary_key=True, index=True)
  user_id = Column(Integer, ForeignKey("users.id"))
  s3_url = Column(Text, nullable=False)
  idcard_type = Column(String(20))
  registered_at = Column(DateTime, default=datetime.utcnow)
  owner_name = Column(String(50))
  extra_info = Column(JSON)

  # 관계
  user = relationship("User", back_populates="idCards")
  retrievalLogs = relationship("RetrievalLog", back_populates="idCard")
