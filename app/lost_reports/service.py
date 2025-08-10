# app/item/service.py

from sqlalchemy.orm import Session
from app.lost_reports.model import LostReports
from app.lost_reports.schema import DeleteItemResponse,UpdateItemResponse,CompleteClaimResponse,CancelClaimResponse, UserItemResponse,UserItemCreate,UserItemUpdate,ClaimRequestResponse
from fastapi import HTTPException
from app.robot.model import Items
from datetime import datetime
from sqlalchemy.exc import SQLAlchemyError
from app.category.model import Category
from app.color.model import Color
from typing import Any, Dict, List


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
# app/lost_reports/service.py (네 경로에 맞춰서)
def createItem(item: UserItemCreate, user_id: int, db: Session) -> LostReports:
    cat = db.get(Category, item.categoryId)
    if not cat or cat.depth < 1:
        raise HTTPException(400, "카테고리는 최소 2차 이상(leaf)이어야 합니다.")

    colors = item.colorId or []
    for cid in colors:
        if not db.get(Color, cid):
            raise HTTPException(400, f"존재하지 않는 색상 ID: {cid}")

    report = LostReports(
        userId=user_id,
        description=item.description,
        categoryId=cat.id,
        colorId=colors,
        lostItemImg=item.lostItemImg,
        # status=item.status  (요청에 없음)
        # 모델 기본값 사용 ("등록됨")
        # createdAt도 모델에서 자동(DateTime)이라 건드릴 필요 없음
    )
    db.add(report)
    db.commit()
    db.refresh(report)
    return report



# 내 분실물 조회
def getAllMyItems(db: Session):
  return db.query(LostReports).all()


def _ensure_list(v) -> List[int]:
    if v is None:
        return None
    if isinstance(v, list):
        return v
    # 문자열로 올 때 방어
    if isinstance(v, str):
        try:
            import json
            return json.loads(v)
        except Exception:
            raise HTTPException(400, "colorId는 리스트 형태여야 합니다.")
    raise HTTPException(400, "colorId는 리스트 형태여야 합니다.")

def updateItem(
    itemId: int,
    userId: int,
    itemData: UserItemUpdate,
    db: Session
) -> UpdateItemResponse:
    item = db.query(LostReports).filter(LostReports.id == itemId).first()
    if not item:
        raise HTTPException(status_code=404, detail="분실물이 존재하지 않습니다.")
    if item.userId != userId:
        raise HTTPException(status_code=403, detail="수정 권한이 없습니다.")

    updateData: Dict[str, Any] = itemData.model_dump(exclude_unset=True)

    # 1) categoryId 검증(옵션)
    if "categoryId" in updateData and updateData["categoryId"] is not None:
        cat = db.get(Category, updateData["categoryId"])
        if not cat or cat.depth < 1:
            raise HTTPException(400, "카테고리는 최소 2차 이상(leaf)이어야 합니다.")

    # 2) colorId 검증/보정(옵션)
    if "colorId" in updateData:
        updateData["colorId"] = _ensure_list(updateData["colorId"])
        if updateData["colorId"]:
            for cid in updateData["colorId"]:
                if not db.get(Color, cid):
                    raise HTTPException(400, f"존재하지 않는 색상 ID: {cid}")

    for key, value in updateData.items():
        setattr(item, key, value)

    try:
        db.commit()
        db.refresh(item)
        # 여기서는 간단히 본문만 반환하고, 라우터에서 categoryTree/Path를 붙인다.
        return UpdateItemResponse.model_validate(item)
    except SQLAlchemyError:
        db.rollback()
        raise HTTPException(500, "서버 오류로 분실물 수정에 실패했습니다.")
    
# 내 분실물 삭제
def deleteItem(itemId: int, userId: int, db: Session) -> DeleteItemResponse:
    item = db.query(LostReports).filter(LostReports.id == itemId).first()
    if not item:
        raise HTTPException(status_code=404, detail="해당 분실물이 존재하지 않습니다.")
    if item.userId != userId:
        raise HTTPException(status_code=403, detail="삭제 권한이 없습니다.")

    try:
        deleted_id = item.id
        db.delete(item)
        db.commit()
        return DeleteItemResponse(id=deleted_id)
    except SQLAlchemyError:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="서버 오류로 분실물 삭제에 실패했습니다."
        )


# 수령 요청 처리
def requestClaim(itemId: int, db: Session) -> ClaimRequestResponse:
    item = db.query(Items).filter(
        Items.id == itemId,
        # LostReports.userId == userId,
        Items.status == "보관중"
    ).first()
    if not item:
        raise HTTPException(status_code=404, detail="해당 분실물이 없거나 요청할 수 없는 상태입니다.")

    item.status = "수령중"
    try:
        db.commit()
        db.refresh(item)
        return ClaimRequestResponse.model_validate(item)
    except SQLAlchemyError:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="서버 내부 오류로 수령 요청을 처리하지 못했습니다."
        )


# 수령 취소 및 실패 처리
def cancelClaim(itemId: int, db: Session) -> CancelClaimResponse:
    item = db.query(Items).filter(
        Items.id == itemId,
        # LostReports.userId == userId,
        Items.status == "수령중"
    ).first()
    if not item:
        raise HTTPException(status_code=404, detail="취소할 수령 요청이 없습니다.")
    item.status = "보관중"
    try:
        db.commit()
        db.refresh(item)
        return CancelClaimResponse.model_validate(item)
    except SQLAlchemyError:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="서버 내부 오류로 수령 요청 취소에 실패했습니다."
        )

def completeClaim(itemId: int, db: Session) -> CompleteClaimResponse:
    item = db.query(Items).filter(
        Items.id == itemId,
        # LostReports.userId == userId,
        Items.status == "수령중"
    ).first()
    if not item:
        raise HTTPException(status_code=404, detail="완료할 수령 요청이 없습니다.")
    item.status = "수령완료"
    try:
        db.commit()
        db.refresh(item)
        return CompleteClaimResponse.model_validate(item)
    except SQLAlchemyError:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="서버 내부 오류로 수령 완료 처리에 실패했습니다."
        )