from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from app.robot.schema import RobotItemResponse
from datetime import datetime
from app.robot.model import RobotItem
from app.item.schema import (
  UserItemCreate,
  UserItemResponse,
  UserItemUpdate,
)
from app.item.service import (
  createItem,
  getAllItems,
  getItemById,
  getItemsByUserId,
  updateItem,
  deleteItem,
  getAutocompleteResults,
  requestClaim,
  cancelClaim,
  confirmClaim,
  filterRobotItems
)
from app.database.session import getDb
from app.auth.utils import getCurrentUser

router = APIRouter(
  prefix="/items",
  tags=["Item"]
)

# 분실물 등록
@router.post("/api/v1/item/report", response_model=UserItemResponse)
def registerItem(
  item: UserItemCreate,
  db: Session = Depends(getDb),
  userId: int = Depends(getCurrentUser)
):
  return createItem(item, userId, db)

# 전체 분실물 조회
@router.get("/api/v1/item/filter", response_model=list[UserItemResponse])
def readAllItems(db: Session = Depends(getDb)):
  return getAllItems(db)


# 내 분실물 목록 조회
@router.get("/api/v1/item/my", response_model=list[UserItemResponse])
def readMyItems(
  db: Session = Depends(getDb),
  userId: int = Depends(getCurrentUser)
):
  return getItemsByUserId(userId, db)

# 자동완성 기능
@router.get("/api/v1/item/search", response_model=list[UserItemResponse])
def autocompleteItems(
  q: str = Query(..., min_length=1),
  db: Session = Depends(getDb)
):
  return getAutocompleteResults(db, q)

# 특정 분실물 상세 조회
@router.get("/items/api/v1/item/list/detail/{item_id}")
def readItemById(itemId: int, db: Session = Depends(getDb)):
  item = db.query(RobotItem).filter(RobotItem.id == itemId).first()

  if not item:
    raise HTTPException(status_code=404, detail="해당 로봇 분실물이 존재하지 않습니다.")

  return item

# 분실물 수정
@router.put("/api/v1/item/report/update/{item_id}", response_model=UserItemResponse)
def updateItemById(
  item_id: int,
  itemData: UserItemUpdate,
  db: Session = Depends(getDb),
  userId: int = Depends(getCurrentUser)
):
  return updateItem(item_id, userId, itemData, db)

# 분실물 삭제
@router.delete("/api/v1/item/report/delete/{item_id}")
def deleteItemById(
  item_id: int,
  db: Session = Depends(getDb),
  userId: int = Depends(getCurrentUser)
):
  return deleteItem(item_id, userId, db)

# "내 거 같아요" 수령 요청
@router.post("/api/v1/item/pickup/{item_id}/claim")
def claimItem(
  item_id: int,
  db: Session = Depends(getDb),
  userId: int = Depends(getCurrentUser)
):
  return requestClaim(item_id, userId, db)

@router.post("/claim/{item_id}/cancel")
def cancelRobotClaim(
    item_id: int,
    db: Session = Depends(getDb),
    userId: int = Depends(getCurrentUser)
):
    return cancelClaim(item_id, userId, db)


@router.post("/claim/{item_id}/confirm")
def confirmRobotClaim(
    item_id: int,
    db: Session = Depends(getDb),
    userId: int = Depends(getCurrentUser)
):
    return confirmClaim(item_id, userId, db)


 
 # 카테고리별 분실물 조회
@router.get("/api/v1/item/filter", response_model=list[RobotItemResponse])
def filterItems(
  category: str = Query(None),
  subcategory_big: str = Query(None),
  subcategory_small: str = Query(None),
  color: str = Query(None),
  start_date: datetime = Query(None),
  end_date: datetime = Query(None),
  db:Session = Depends(getDb)
):
  return filterRobotItems(db, category, subcategory_big, subcategory_small, color, start_date, end_date)
