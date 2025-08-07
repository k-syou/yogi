# router.py
from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import Optional, List
from app.all_response import ResponseEnvelope
from app.database.session import getDb
from app.search.schema import ItemWithDetail
from app.search.service import (
  filterItemsByKeyword,
  getAllCategories,
  getAllColors,
  buildCategoryChain
)
from app.color.model import Color

router = APIRouter(prefix="/api/v1/search", tags=["Search"])

# app/search/router.py

@router.get(
    "/full",
    response_model=ResponseEnvelope[dict],  # total과 items 포함하도록 타입 변경
    summary="전체 검색 (아이템+카테고리+색상)"
)
def searchFull(
    query: Optional[str] = Query(None),
    categoryId: Optional[int] = Query(None),
    colorIds: Optional[List[int]] = Query(None),  
    db: Session = Depends(getDb)
):
    items = filterItemsByKeyword(db, query, categoryId, colorIds)
    fullCategories = getAllCategories(db)
    allColors = getAllColors(db)

    result_items = []
    for item in items:
        chain = buildCategoryChain(fullCategories, item.categoryId)
        color_data = next((c for c in allColors if c["id"] == item.colorId), None)
        result_items.append({
            "id": item.id,
            "title": item.title,
            "foundLocation": item.foundLocation,
            "imageUrl" :item.imageUrl,
            "registeredDate": item.registeredDate,
            "status": item.status,
            "category": chain,
            "color": color_data
        })

    total = len(result_items)
    message = (
        "조건에 맞는 분실물이 없습니다."
        if total == 0
        else f"{total}개의 분실물이 조회되었습니다."
    )

    return ResponseEnvelope(
        status="success",
        data={
            "total": total,
            "items": result_items
        },
        message=message
    )
