# app/search/schema.py

from pydantic import BaseModel
from typing import List, Optional
from datetime import date

class SearchItemResponse(BaseModel):
  item_id: int
  title: str
  found_location: str
  registered_time: date
  status: str

  class Config:
    from_attributes = True

class CategoryTree(BaseModel):
  category_id: int
  title: str
  children: List["CategoryTree"] = []

  class Config:
    orm_mode = True

CategoryTree.model_rebuild()

class ColorOption(BaseModel):
  color_id: int
  colorName: str
  hexValue: str

  class Config:
    orm_mode = True

class SearchFullResponse(BaseModel):
  items: List[SearchItemResponse]


class ItemSummary(BaseModel):
  item_id: int
  title: str
  found_location: str
  registered_time: date
  status: str