from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from datetime import datetime
from app.all_response import ResponseEnvelope,ErrorEnvelope

from app.lost_reports.schema import (
  UserItemCreate,
  UserItemResponse,
  UserItemUpdate,
  CreateItemResponse
)
from app.lost_reports.service import (
  createItem,
  getAllMyItems,
  getItemById,
  getItemsByUserId,
  updateItem,
  deleteItem,
  requestClaim,
  cancelClaim,
  confirmClaim,

)
from app.database.session import getDb
from app.auth.utils import getCurrentUser

router = APIRouter(prefix="/api/v1/my",tags=["Item"])

## 유저관련 기능
# 내 분실물 등록
@router.post(
      "/report/register", 
      response_model=ResponseEnvelope[CreateItemResponse],
      responses={
          403: {
              "model": ErrorEnvelope,
              "description": "잘못된 파라미터"
          },
      },      
  )
def registerItem(
  item: UserItemCreate,
  db: Session = Depends(getDb),
  userId: int = Depends(getCurrentUser)
):
  item = createItem(item, userId, db)
  return ResponseEnvelope(
        status="success",
        data=item,
        message="개인 물품 등록 완료",
    )
# 내 분실물 목록 조회
@router.get("/report/list", response_model=list[UserItemResponse])
def readMyItems(
  db: Session = Depends(getDb),
  userId: int = Depends(getCurrentUser)
):
  return getItemsByUserId(userId, db)

# 내 분실물 상세 조회
@router.get(
    "/report/{item_id}",
    response_model=UserItemResponse,
    summary="내가 등록한 분실물 상세조회",
    description="로그인한 유저가 등록한 분실물 하나를 ID로 조회합니다."
)
def readItemById(
    item_id: int,
    db: Session = Depends(getDb),
    userId: int = Depends(getCurrentUser)
):
    # service 레이어에서 권한검사 포함
    return getItemById(item_id, userId, db)

# 내가 등록한 분실물 수정
@router.put("/report/update/{item_id}", response_model=UserItemResponse)
def updateItemById(
  item_id: int,
  itemData: UserItemUpdate,
  db: Session = Depends(getDb),
  userId: int = Depends(getCurrentUser)
):
  return updateItem(item_id, userId, itemData, db)

# 내가 등록한 분실물 삭제
@router.delete("/report/delete/{item_id}")
def deleteItemById(
  item_id: int,
  db: Session = Depends(getDb),
  userId: int = Depends(getCurrentUser)
):
  return deleteItem(item_id, userId, db)

# 분실물 수령 요청
@router.post("/pickup/claim/{item_id}")
def claimItem(
  item_id: int,
  db: Session = Depends(getDb),
  userId: int = Depends(getCurrentUser)
):
  return requestClaim(item_id, userId, db)

# 분실물 수령 요청 취소
@router.post("/pickup/cancel/{item_id}")
def cancelRobotClaim(
    item_id: int,
    db: Session = Depends(getDb),
    userId: int = Depends(getCurrentUser)
):
    return cancelClaim(item_id, userId, db)

# 분실물 수령 완료
@router.post("/pickup/confirm")
def confirmRobotClaim(
    item_id: int,
    db: Session = Depends(getDb),
    userId: int = Depends(getCurrentUser)
):
    return confirmClaim(item_id, userId, db)