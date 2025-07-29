# app/item/schema.py

from pydantic import BaseModel
from datetime import datetime
from typing import Optional


# ✅ 먼저 Update부터 정의 (순서 정리)
class UserItemUpdate(BaseModel):
  title: Optional[str] = None
  category: Optional[str] = None
  location: Optional[str] = None
  imageUrl: Optional[str] = None
  robotId: Optional[str] = None


class UserItemCreate(BaseModel):
  category: str
  createdAt: datetime

  name: Optional[str] = None
  title: Optional[str] = None
  location: Optional[str] = None
  imageUrl: Optional[str] = None
  robotId: Optional[str] = None


class UserItemResponse(BaseModel):
  id: int
  title: Optional[str] = None
  category: str
  status: str
  createdAt: datetime
  robotId: Optional[str] = None
  userId: Optional[int] = None

  class Config:
      from_attributes = True

class ItemStatusUpdate(BaseModel):
  status: str