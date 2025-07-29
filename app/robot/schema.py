# app/robot/schema.py

from pydantic import BaseModel
from typing import Optional
from datetime import datetime

class RobotItemCreate(BaseModel):
    imageUrl: str
    robotId: str
    autoLocation: str

class RobotItemResponse(BaseModel):
    category: str
    subcategory_big: Optional[str]
    subcategory_small: Optional[str]
    color: Optional[str]
    image_url: str
    slot_id: int
    status: str
    found_location: str
    registered_time: datetime

    class Config:
      from_attributes = True