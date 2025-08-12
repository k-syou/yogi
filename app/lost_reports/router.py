from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from datetime import datetime
from app.all_response import ResponseEnvelope,ErrorEnvelope

from app.lost_reports.schema import (
  UserItemCreate,
  UserItemResponse,
  UserItemUpdate,
  ClaimRequestResponse,
  CancelClaimResponse,
  CompleteClaimResponse,
  UpdateItemResponse,
  DeleteItemResponse
  
)
from app.lost_reports.service import (
  createItem,
  getItemById,
  getItemsByUserId,
  updateItem,
  deleteItem,
  requestClaim,
  cancelClaim,
  completeClaim,

)
from app.database.session import getDb
from app.auth.utils import getCurrentUser

router = APIRouter(prefix="/api/v1/my",tags=["Item"])


def _get_category_chain_dict(db: Session, category_id: int):
    # 루트→리프 단일 경로 트리를 dict로 구성
    from app.category.model import Category
    chain = []
    cur = db.get(Category, category_id)
    while cur:
        chain.append({"id": cur.id, "title": cur.title, "children": []})
        if not cur.parentId:
            break
        cur = db.get(Category, cur.parentId)
    chain.reverse()
    # children으로 한 줄 사슬 연결
    for i in range(len(chain) - 1):
        chain[i]["children"] = [chain[i+1]]
    return chain[0] if chain else None

def _chain_to_path(chain_dict: dict | None) -> str | None:
    if not chain_dict:
        return None
    names = []
    cur = chain_dict
    while cur:
        names.append(cur["title"])
        cur = cur["children"][0] if cur.get("children") else None
    return "?".join(names)

## 유저관련 기능
# 내 분실물 등록
@router.post("/report/register",
    summary="내 분실물 등록",
    response_model=ResponseEnvelope[UserItemResponse],
    responses={403: {"model": ErrorEnvelope, "description": "잘못된 파라미터"}})
def report_lost_item(
    body: UserItemCreate,
    db: Session = Depends(getDb),
    current_user = Depends(getCurrentUser),
):
    report = createItem(body, user_id=current_user.id, db=db)

    base = UserItemResponse.model_validate(report)  # from_attributes 이미 켜져 있음
    chain_dict = _get_category_chain_dict(db, report.categoryId)

    payload = base.model_copy(update={
        "categoryTree": chain_dict,
        "username": current_user.username, 
        "userId": current_user.id       
    })
    return ResponseEnvelope(status="success", data=payload, message="분실물 등록이 완료되었습니다.")

# 내 분실물 목록 조회
@router.get("/report/list",
    summary="내가 등록한 분실물 목록 조회",
    response_model=ResponseEnvelope[list[UserItemResponse]]
)
def readMyItems(
    db: Session = Depends(getDb),
    current_user = Depends(getCurrentUser)
):
    items = getItemsByUserId(current_user.id, db)

    result = []
    for it in items:
        base = UserItemResponse.model_validate(it)  # from_attributes 켜짐
        chain = _get_category_chain_dict(db, it.categoryId)
        result.append(base.model_copy(update={
            "categoryTree": chain,
            "username": current_user.username,
            "userId": current_user.id
        }))
    return ResponseEnvelope(
        status="success",
        data=result,
        message="내 분실물 목록 조회",
    )


# 내 분실물 상세 조회
# app/lost_reports/router.py - 상세조회 교체본
@router.get(
    "/report/{item_id}",
    response_model=ResponseEnvelope[UserItemResponse],
    summary="내가 등록한 분실물 상세조회",
    description="로그인한 유저가 등록한 분실물 하나를 ID로 조회합니다."
)
def readItemById(
    item_id: int,
    db: Session = Depends(getDb),
    current_user = Depends(getCurrentUser)
):
    # 1) 서비스에서 권한검사 포함 조회
    item = getItemById(item_id, current_user.id, db)

    # 2) ORM -> 응답모델 직렬화
    base = UserItemResponse.model_validate(item, from_attributes=True)

    # 3) 부모 카테고리 체인 계산 후 주입
    chain = _get_category_chain_dict(db, item.categoryId)  # categoryId는 모델에 존재
    payload = base.model_copy(update={
        "categoryTree": chain,
        "username": current_user.username,
        "userId": current_user.id
    })

    return ResponseEnvelope(
        status="success",
        data=payload,
        message=f"내 {item_id}분실물 상세 조회",
    )



# app/item/router.py (updateItemById 교체)
# app/lost_reports/router.py (updateItemById 교체)

@router.put(
    "/report/update/{item_id}",
    response_model=ResponseEnvelope[UpdateItemResponse],
    summary="내가 등록한 분실물 수정",
)
def updateItemById(
    item_id: int,
    itemData: UserItemUpdate,
    db: Session = Depends(getDb),
    current_user = Depends(getCurrentUser)
):
    # 1) 수정 실행
    _ = updateItem(item_id, current_user.id, current_user.username, itemData, db)  # 반환값 안 써도 됨

    # 2) 갱신된 ORM 다시 조회해서 확실한 categoryId 확보
    updated = getItemById(item_id, current_user.id, current_user.username, db)

    # 3) 응답 모델로 직렬화
    base = UpdateItemResponse.model_validate(updated, from_attributes=True)

    # 4) 부모 카테고리 체인/경로 계산
    chain = _get_category_chain_dict(db, updated.categoryId)

    enriched = base.model_copy(update={
        "categoryTree": chain,
        "username": current_user.username,
        "userId": current_user.id
    })
    return {
        "status": "success",
        "data": enriched,
        "message": f"{item_id}번 분실물이 성공적으로 수정되었습니다."
    }


# app/item/router.py (deleteItemById 그대로 두되, 필요시 메시지만 수정)

@router.delete(
    "/report/delete/{item_id}",
    response_model=ResponseEnvelope[DeleteItemResponse],
    summary="내가 등록한 분실물 삭제",
)
def deleteItemById(
    item_id: int,
    db: Session = Depends(getDb),
    current_user = Depends(getCurrentUser)
):
    payload = deleteItem(item_id, current_user.id, db)
    return {
        "status": "success",
        "data": payload,
        "message": f"{item_id}번 분실물이 성공적으로 삭제되었습니다."
    }



# 분실물 수령 요청
@router.post("/pickup/claim/{item_id}",
    response_model=ResponseEnvelope[ClaimRequestResponse],
    summary="분실물 수령 요청")
def claimItem(
    item_id: int,
    db: Session = Depends(getDb),
    current_user = Depends(getCurrentUser)  # 토큰 필수
):
    payload = requestClaim(item_id, db)     # 서비스는 그대로
    return {"status": "success", "data": payload,
            "message": f"{item_id}번 분실물에 수령 요청을 보냈습니다."}

# 취소
@router.post("/pickup/cancel/{item_id}",
    response_model=ResponseEnvelope[CancelClaimResponse],
    summary="분실물 수령 요청 취소")
def cancelItem(
    item_id: int,
    db: Session = Depends(getDb),
    current_user = Depends(getCurrentUser)  # 토큰 필수
):
    payload = cancelClaim(item_id, db)      # 한 번만 호출!
    return {"status": "success", "data": payload,
            "message": f"{item_id}번 분실물 수령 요청이 취소되었습니다."}

# 완료
@router.post("/pickup/complete/{item_id}",
    response_model=ResponseEnvelope[CompleteClaimResponse],
    summary="분실물 수령 완료")
def completeItem(
    item_id: int,
    db: Session = Depends(getDb),
    current_user = Depends(getCurrentUser)  # 토큰 필수
):
    payload = completeClaim(item_id, db)    # 한 번만 호출!
    return {"status": "success", "data": payload,
            "message": f"{item_id}번 분실물이 성공적으로 수령 완료되었습니다."}
