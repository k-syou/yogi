from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.database.session import getDb
from app.category.model import Category
from app.category.utils import buildCategoryTree
from app.all_response import ResponseEnvelope
from app.category.schema import CategoryResponse

router = APIRouter(prefix="/api/v1/categories", tags=["Category"])

@router.get("/tree",
        response_model=ResponseEnvelope[list[CategoryResponse]],
        summary="카테고리 전체 조회"        
        )
def getCategoryTree(db: Session = Depends(getDb)):
  categories = db.query(Category).all()
  tree = buildCategoryTree(categories)
  return {
    "status": "success",
    "data": tree,
    "message": "전체 카테고리 목록 조회 성공"  
  }