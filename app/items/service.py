# app/item/service.py

from sqlalchemy.orm import Session
from app.lost_reports.model import LostReports
from app.lost_reports.schema import UserItemResponse,UserItemCreate,UserItemUpdate
from fastapi import HTTPException
from app.robot.model import Items
from datetime import datetime,timedelta
from sqlalchemy.exc import SQLAlchemyError

# 최근 분실물 리스트 (최근 3일 이내)
def getRecentRobotItems(db: Session, days: int = 3):
    cutoff_date = datetime.utcnow().date() - timedelta(days=days)
    return db.query(Items).filter(Items.registered_time >= cutoff_date).order_by(Items.registered_time.desc()).all()
# 전체 리스트
def getAllRobotItems(db: Session):
    return db.query(Items).all()

# 필터를 통한 분실물 조회 
def filterRobotItems(
    db: Session, 
    category: str = None, 
    color: str = None,
    start_date: datetime = None,
    end_date: datetime = None
):
  
  query = db.query(Items)

  if category:
    query = query.filter(Items.category == category)
  if color:
    query = query.filter(Items.color == color)
  if start_date:
    query = query.filter(Items.registered_time >= start_date)
  if end_date:
    query = query.filter(Items.registered_time <= end_date)

  return query.all()

# # 특정 분실물 조회
# def getItemById(itemId: int, db: Session):
#   return db.query(Item).filter(Item.id == itemId).first()

