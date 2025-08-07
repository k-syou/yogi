from __future__ import annotations
from pydantic import BaseModel
from typing import List

class CategoryResponse(BaseModel):
  id: int
  title: str
  parentId: int | None
  depth: int
  children: List[CategoryResponse] = []

  class Config:
    orm_mode = True
