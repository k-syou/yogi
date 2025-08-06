# search/schema.py
from pydantic import BaseModel
from typing import List
from datetime import date

# 🔹 분실물 요약 응답
class SearchItemResponse(BaseModel):
  item_id: int
  title: str
  found_location: str
  registered_time: date
  status: str

  class Config:
    from_attributes = True


# 🔹 카테고리 트리 구조
class CategoryTree(BaseModel):
  category_id: int
  title: str
  children: List["CategoryTree"] = []

  class Config:
    orm_mode = True

CategoryTree.model_rebuild()  # ← self-referencing 때문에 필수


# 🔹 색상 옵션
class ColorOption(BaseModel):
  color_id: int
  colorName: str
  hexValue: str

  class Config:
    orm_mode = True


# ✅ 최종 통합 응답 스키마
class SearchFullResponse(BaseModel):
  items: List[SearchItemResponse]
  categories: List[CategoryTree]
  colors: List[ColorOption]
