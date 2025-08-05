from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import Optional

from app.database.session import getDb
from app.search.schema import SearchFullResponse
from app.search.service import (
  filterItemsByKeyword,
  getAllCategories,
  getAllColors,
  buildCategoryTree
)

router = APIRouter(prefix="/api/v1/search", tags=["Search"])

@router.get("/full", response_model=SearchFullResponse)
def searchFull(
  keyword: Optional[str] = Query(None),
  db: Session = Depends(getDb)
):
  items = filterItemsByKeyword(db, keyword)
  categories = getAllCategories(db)
  colors = getAllColors(db)

  return {
    "items": [
      {
        "item_id": item.id,
        "title": item.title,
        "found_location": item.found_location,
        "registered_time": item.registered_time,
        "status": item.status
      }
      for item in items
    ]
  }
