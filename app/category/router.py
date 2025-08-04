from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.database.session import getDb
from app.category.service import getAllCategories
from app.category.schema import CategoryResponse

router = APIRouter(prefix="/api/v1/categories", tags=["Categories"])

@router.get("/", response_model=list[CategoryResponse])
def readAllCategories(db: Session = Depends(getDb)):
  return getAllCategories(db)
