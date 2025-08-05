# app/robot/schema.py

from pydantic import BaseModel
from typing import Optional
from datetime import date

class RobotItemCreate(BaseModel):
    imageUrl: str
    robotId: str
    autoLocation: str

class RobotItemResponse(BaseModel):
    category: str
    color: Optional[str]
    image_url: str
    slot_id: int
    status: str
    found_location: str
    registered_time: date

    class Config:
      from_attributes = True