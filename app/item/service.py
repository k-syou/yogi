# app/item/service.py

from sqlalchemy.orm import Session
from app.item.model import Item
from app.item.schema import UserItemCreate,UserItemUpdate, ItemStatusUpdate
from fastapi import HTTPException
from app.robot.model import RobotItem
from datetime import datetime


def createItem(item: UserItemCreate, userId: int, db: Session):
  newItem = Item(
    title=item.title,
    category=item.category,
    status="등록",
    createdAt=item.createdAt,
    robotId=item.robotId,
    userId=userId
)
  db.add(newItem)
  db.commit()
  db.refresh(newItem)
  return newItem

def getAllItems(db: Session):
  return db.query(Item).all()

def getItemById(itemId: int, db: Session):
  return db.query(Item).filter(Item.id == itemId).first()

def getItemsByUserId(userId: int, db: Session):
  return db.query(Item).filter(Item.userId == userId).all()


def updateItem(itemId: int, userId: int, itemData: UserItemUpdate, db: Session):
  item = db.query(Item).filter(Item.id == itemId).first()

  # ✅ 존재 여부 확인
  if not item:
    raise HTTPException(status_code=404, detail="분실물이 존재하지 않습니다.")

  # ✅ 본인 확인
  if item.userId != userId:
    raise HTTPException(status_code=403, detail="수정 권한이 없습니다.")

  # ✅ 수정 가능한 필드만 업데이트
  updateData = itemData.dict(exclude_unset=True)
  for key, value in updateData.items():
    setattr(item, key, value)

  db.commit()
  db.refresh(item)
  return item


def deleteItem(itemId: int, userId: int, db: Session):
  item = db.query(Item).filter(Item.id == itemId).first()

  if not item:
    raise HTTPException(status_code=404, detail="해당 분실물이 존재하지 않습니다.")

  if item.userId != userId:
    raise HTTPException(status_code=403, detail="삭제 권한이 없습니다.")

  db.delete(item)
  db.commit()
  return {"message": "분실물이 성공적으로 삭제되었습니다."}

CHO = ['ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ',
       'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ', 'ㅅ',
       'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ',
       'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ']

def getChosung(text: str) -> str:
  result = ""
  for char in text:
    if '가' <= char <= '힣':
      base = ord(char) - ord('가')
      cho_index = base // (21 * 28)
      result += CHO[cho_index]
    else:
      result += char
  return result


def getAutocompleteResults(db: Session, q: str):
  items = db.query(Item).all()
  qChosung = getChosung(q)

  result = []
  for item in items:
    title = item.category or ""
    description = getattr(item, "description", "")

    titleChosung = getChosung(title)
    descChosung = getChosung(description)

    if (
      q in title or
      q in description or
      q in titleChosung or
      q in descChosung or
      qChosung in titleChosung or
      qChosung in descChosung
    ):
      result.append(item)

  return result

# 수령 요청 처리
def requestClaim(itemId: int, userId: int, db: Session):
    # ✅ 로그인 여부 확인: Depends(getCurrentUser)에서 이미 걸러짐

    item = db.query(RobotItem).filter(RobotItem.id == itemId).first()

    if not item:
        raise HTTPException(status_code=404, detail="로봇 분실물이 존재하지 않습니다.")

    if item.status != "보관중":
        raise HTTPException(status_code=400, detail="이미 수령 요청 중이거나 수령된 분실물입니다.")

    item.status = "수령대기"
    item.claimer_id = userId
    db.commit()
    db.refresh(item)

    return {"message": f"{itemId}번 분실물에 수령 요청을 보냈습니다."}

# 수령 취소 및 실패 처리
def cancelClaim(itemId: int, userId: int, db: Session):
    item = db.query(RobotItem).filter(RobotItem.id == itemId).first()

    if not item:
        raise HTTPException(status_code=404, detail="로봇 분실물이 존재하지 않습니다.")

    if item.status != "수령대기":
        raise HTTPException(status_code=400, detail="현재 수령 요청 상태가 아닙니다.")

    # if item.user_id != userId:
    #     raise HTTPException(status_code=403, detail="수령 요청한 사용자만 취소할 수 있습니다.")

    item.status = "보관중"
    # item.user_id = None
    db.commit()
    db.refresh(item)

    return {"message": "수령 요청이 취소되었습니다."}

# 수령 확정 처리
def confirmClaim(itemId: int, userId: int, db: Session):
    item = db.query(RobotItem).filter(RobotItem.id == itemId).first()

    if not item:
        raise HTTPException(status_code=404, detail="로봇 분실물이 존재하지 않습니다.")

    if item.status != "수령대기":
        raise HTTPException(status_code=400, detail="수령 요청 상태가 아니므로 확정할 수 없습니다.")


    item.status = "수령확정"
    db.commit()
    db.refresh(item)

    return {"message": "수령이 확정되었습니다."}


# 필터를 통한 분실물 조회 
def filterRobotItems(
    db: Session, 
    category: str = None, 
    subcategory_big: str = None, 
    subcategory_small: str = None, 
    color: str = None,
    start_date: datetime = None,
    end_date: datetime = None
):
  
  query = db.query(RobotItem)

  if category:
    query = query.filter(RobotItem.category == category)
  if subcategory_big:
    query = query.filter(RobotItem.subcategory_big == subcategory_big)
  if subcategory_small:
    query = query.filter(RobotItem.subcategory_small == subcategory_small)
  if color:
    query = query.filter(RobotItem.color == color)
  if start_date:
    query = query.filter(RobotItem.registered_time >= start_date)
  if end_date:
    query = query.filter(RobotItem.registered_time <= end_date)

  return query.all()