# app/item/service.py

from sqlalchemy.orm import Session
from app.lost_reports.model import LostReports
from app.lost_reports.schema import UserItemResponse,UserItemCreate,UserItemUpdate
from fastapi import HTTPException
from app.robot.model import Items
from datetime import datetime
from sqlalchemy.exc import SQLAlchemyError

# 특정 분실물 조회
def getItemById(itemId: int, userId: int, db: Session) -> LostReports:
    item = db.query(LostReports).filter(LostReports.id == itemId).first()
    if not item:
        raise HTTPException(status_code=404, detail="분실물이 존재하지 않습니다.")
    if item.userId != userId:
        raise HTTPException(status_code=403, detail="조회 권한이 없습니다.")
    return item

# 특정 사용자의 분실물 조회
def getItemsByUserId(userId: int, db: Session):
  return db.query(LostReports).filter(LostReports.userId == userId).all()


# 내 분실물 등록
def createItem(item: UserItemCreate, userId: int, db: Session):
    # 필수 입력 값 확인
    if not item.category or item.category.strip() == "":
        raise HTTPException(status_code=400, detail="카테고리는 필수 입력 항목입니다.")

    try: 
      newItem = LostReports(
        description=item.description,
        category=item.category,
        color=item.color,
        status="등록",
        createdAt=datetime.utcnow(),
        userId=userId
      )
      db.add(newItem)
      db.commit()
      db.refresh(newItem)
      
      return {
        "message": "분실물이 성공적으로 등록되었습니다.",
        "item": UserItemResponse.model_validate(newItem)
        }
    
    # DB 작업 중 예외가 발생할 수 있다는 점을 대비해서 쓰는 것
    except SQLAlchemyError:
      db.rollback()
      raise HTTPException(
          status_code=500,
          detail="서버 내부 오류로 분실물 등록에 실패했습니다. 잠시 후 다시 시도해주세요."
      )

# 내 분실물 조회
def getAllMyItems(db: Session):
  return db.query(LostReports).all()

# 내 분실물 수정
def updateItem(itemId: int, userId: int, itemData: UserItemUpdate, db: Session):
 
  item = db.query(LostReports).filter(LostReports.id == itemId).first()
  print(f"[DEBUG] updateItem → report.id={itemId}, item.userId={item.userId!r}, current userId={userId!r}")

  # 존재 여부 확인
  if not item:
    raise HTTPException(status_code=404, detail="분실물이 존재하지 않습니다.")

  # 본인 확인
  if item.userId != userId:
    raise HTTPException(status_code=403, detail="수정 권한이 없습니다.")

  # 수정 가능한 필드만 업데이트
  updateData = itemData.dict(exclude_unset=True)
  for key, value in updateData.items():
    setattr(item, key, value)

  db.commit()
  db.refresh(item)
  return item

# 내 분실물 삭제
def deleteItem(itemId: int, userId: int, db: Session):
  item = db.query(LostReports).filter(LostReports.id == itemId).first()

  if not item:
    raise HTTPException(status_code=404, detail="해당 분실물이 존재하지 않습니다.")

  if item.userId != userId:
    raise HTTPException(status_code=403, detail="삭제 권한이 없습니다.")

  db.delete(item)
  db.commit()
  return {"message": "분실물이 성공적으로 삭제되었습니다."}


# 수령 요청 처리
def requestClaim(itemId: int, userId: int, db: Session):
    # 로그인 여부 확인: Depends(getCurrentUser)에서 이미 걸러짐

    item = db.query(Items).filter(Items.id == itemId).first()

    if not item:
        raise HTTPException(status_code=404, detail="로봇 분실물이 존재하지 않습니다.")

    if item.status != "보관중":
        raise HTTPException(status_code=400, detail="이미 수령 요청 중이거나 수령된 분실물입니다.")

    item.status = "수령대기"
    item.claimer_id = userId
    db.commit()
    
    db.refresh(item)
    CONTROL_FACE_OPEN_URL = "http://i13a105.p.ssafy.io:8000/command/face-open"
    try:
        device_id = "raspberry01"  # 네 로직 그대로
        # user_id만 보내고 싶다면 user_name=str(userId) 로 충분
        with httpx.Client(timeout=5.0) as client:
            client.post(
                CONTROL_FACE_OPEN_URL,
                data={
                    "device_id": device_id,
                    "user_name": str(userId),  # 숫자면 문자열로
                    "item_id": str(itemId),   # face-open이 Form(...) 받으면 자동 캐스팅
                },
                headers={"Accept": "application/json"},
            )
    except Exception as e:
        # 실패해도 메인 플로우는 깨지지 않게 경고만 찍고 무시
        # (원하면 log.warning 으로 바꿔)
        print(f"[requestClaim] control call failed: {e}")

    return {"message": f"{itemId}번 분실물에 수령 요청을 보냈습니다."}

# 수령 취소 및 실패 처리
def cancelClaim(itemId: int, userId: int, db: Session):
    item = db.query(Items).filter(Items.id == itemId).first()

    if not item:
        raise HTTPException(status_code=404, detail="로봇 분실물이 존재하지 않습니다.")

    if item.status != "수령대기":
        raise HTTPException(status_code=400, detail="현재 수령 요청 상태가 아닙니다.")

    item.status = "보관중"
    # item.user_id = None
    db.commit()
    db.refresh(item)

    return {"message": "수령 요청이 취소되었습니다."}

# 수령 확정 처리
def confirmClaim(itemId: int, userId: int, db: Session):
    item = db.query(Items).filter(Items.id == itemId).first()

    if not item:
        raise HTTPException(status_code=404, detail="로봇 분실물이 존재하지 않습니다.")

    if item.status != "수령대기":
        raise HTTPException(status_code=400, detail="수령 요청 상태가 아니므로 확정할 수 없습니다.")


    item.status = "수령확정"
    db.commit()
    db.refresh(item)

    return {"message": "수령이 확정되었습니다."}