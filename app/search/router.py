# app/search/router.py

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from typing import Optional

from app.all_response import ResponseEnvelope
from app.database.session import getDb
from app.search.schema import (
    SearchItemResponse,
    CategoryTree,
    ColorOption,
    SearchFullResponse,
)
from app.search.service import (
    filterItemsByKeyword,
    getAllCategories,
    buildCategoryTree,
)
from app.category.model import Category
from app.color.model import Color

router = APIRouter(prefix="/api/v1/search", tags=["Search"])

@router.get(
    "/full",
    response_model=ResponseEnvelope[SearchFullResponse],
    summary="전체 검색 (아이템+카테고리+색상)"
)
def searchFull(
    keyword: Optional[str] = Query(None),
    category: Optional[str] = Query(None),
    color: Optional[str] = Query(None),
    db: Session = Depends(getDb)
):
    # 1) 필터링된 아이템 조회
    items = filterItemsByKeyword(db, keyword, category, color)

    # 2) 사용된 카테고리·색상 ID 수집
    usedCategoryIds = {item.categoryId for item in items if item.categoryId}
    usedColorIds    = {item.colorId    for item in items if item.colorId}

    # 3) 실제 사용된 색상 조회
    matchedColors = db.query(Color).filter(Color.id.in_(usedColorIds)).all()

    # 4) 전체 카테고리 트리 → 사용된 부분만 필터
    allCategories = getAllCategories(db)
    fullTree      = buildCategoryTree(allCategories)

    def filterTree(tree):
        result = []
        for node in tree:
            filteredChildren = filterTree(node["children"])
            if node["category_id"] in usedCategoryIds or filteredChildren:
                result.append({
                    "category_id": node["category_id"],
                    "title": node["title"],
                    "children": filteredChildren
                })
        return result

    filteredCategoryTree = filterTree(fullTree)

    # 5) 최종 응답 포맷
    return {
        "status": "success",
        "data": {
            "items": [
                SearchItemResponse.model_validate({
                    "item_id": item.id,
                    "title": item.title,
                    "found_location": item.found_location,
                    "registered_time": item.registered_time,
                    "status": item.status
                }) for item in items
            ],
            "categories": [
                CategoryTree.model_validate(node) for node in filteredCategoryTree
            ],
            "colors": [
                ColorOption.model_validate({
                    "color_id": c.id,
                    "colorName": c.colorName,
                    "hexValue": c.hexValue
                }) for c in matchedColors
            ]
        },
        "message": "조회 성공"
    }
