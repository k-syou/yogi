from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from app.database.session import getDb
from app.color.service import getAllColors
from app.color.schema import ColorResponse

router = APIRouter(prefix="/api/v1/colors", tags=["Colors"])

@router.get("/", response_model=list[ColorResponse])
def readAllColors(db: Session = Depends(getDb)):
  return getAllColors(db)
