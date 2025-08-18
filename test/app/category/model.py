from sqlalchemy import Column, Integer, String, ForeignKey
from sqlalchemy.orm import relationship
from app.database.session import Base

# 분실물 카테고리(대/중/소 분류)를 저장하는 테이블
class Category(Base):
  __tablename__ = "categories"

  id = Column(Integer, primary_key=True, index=True)
  title = Column(String(50), nullable=False) # 카테고리명
  parentId = Column(Integer, ForeignKey("categories.id"), nullable=True) # 상위 카테고리
  depth = Column(Integer, default=0) # 깊이

  children = relationship("Category")
