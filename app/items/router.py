from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from app.robot.schema import RobotItemResponse
from datetime import date
from app.robot.model import Items

from app.items.service import (
  filterRobotItems,
  getRecentRobotItems,
  getAllRobotItems
)
from app.database.session import getDb
from app.auth.utils import getCurrentUser

router = APIRouter(prefix="/api/v1/item",tags=["Item"])

# 최근 3일이내 분실물 리스트
@router.get("/list/recent", response_model=list[RobotItemResponse])
def get_recent_items(
    days: int = Query(3, ge=1, le=30),
    db: Session = Depends(getDb)
):
    return getRecentRobotItems(db, days)

# 로봇 분실물 목록 조회 (필터링)
@router.get("/list/filter", response_model=list[RobotItemResponse])
def get_items(
    category: str = Query(None),
    color: str = Query(None),
    start_date: date = Query(None),
    end_date: date = Query(None),
    db: Session = Depends(getDb)
):
    if not any([category, color, start_date, end_date]):
        return getAllRobotItems(db)  # 전체 조회
    else:
        return filterRobotItems(db, category, color, start_date, end_date)

# 특정 분실물 상세 조회
@router.get("/list/detail/{item_id}")
def readItemById(itemId: int, db: Session = Depends(getDb)):
  item = db.query(Items).filter(Items.id == itemId).first()

  if not item:
    raise HTTPException(status_code=404, detail="해당 로봇 분실물이 존재하지 않습니다.")

  return item


