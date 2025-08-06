from fastapi import APIRouter, Depends, HTTPException, Query, Request
from sqlalchemy.orm import Session, joinedload
from app.robot.schema import ShortcutCategory, CategoryResponse, RobotItemResponse, LatestRobotItemResponse,DetialRobotItemResponse
from datetime import date, datetime
from typing import Optional, List
from uuid import uuid4
from app.category.model import Category
from app.robot.model import Items
from app.all_response import ResponseEnvelope,ErrorEnvelope
from app.items.service import (
  filterRobotItems,
  getLatestRobotItems,
  getAllRobotItems,
  getCategoryPath_list,
  buildCategoryTreeFromPath
)
from app.database.session import getDb
from app.auth.utils import getCurrentUser

router = APIRouter(prefix="/api/v1/item",tags=["Item"])

# 최근 분실물 조회 
@router.get(
    "/list/latest",
    response_model=ResponseEnvelope[List[LatestRobotItemResponse]],
    summary="최신 분실물 5건 조회",
    description="등록일 기준 최신 순으로 최대 5건의 분실물을 조회합니다.",
    responses={
        404: {"model": ErrorEnvelope, "description": "등록된 분실물이 없습니다."},
    },
)
def get_latest_items(
    db: Session = Depends(getDb)
):
    items = getLatestRobotItems(db, limit=5)
    if not items:
        raise HTTPException(status_code=404, detail="등록된 분실물이 없습니다.")
    return ResponseEnvelope(
        status="success",
        data=items,
        message=f"최신 분실물 {len(items)}건 조회 성공"
    )

# 로봇 분실물 목록 조회 (필터링)
# @router.get(
#     "/list/filter",
#     response_model=ResponseEnvelope[List[RobotItemResponse]],
#     summary="필터링된 분실물 목록 조회",
#     description="category, color, start_date, end_date 중 하나 이상으로 조회합니다.",
#     responses={
#         400: {"model": ErrorEnvelope, "description": "잘못된 요청 파라미터"},
#     },
# )
# def getItems(
#     request: Request,
#     category: Optional[int] = Query(None, description="카테고리 필터"),
#     color:    Optional[str] = Query(None, description="색상 필터"),
#     start_date: Optional[str] = Query(None, description="조회 시작일(YYYY-MM-DD)"),
#     end_date:   Optional[str] = Query(None, description="조회 종료일(YYYY-MM-DD)"),
#     db: Session = Depends(getDb)
# ):
#     # 0) Trace ID 준비 (필요 시)
#     trace_id = str(uuid4())

#     # 1) 허용된 쿼리키만 있는지 검사
#     allowed = {"category", "color", "start_date", "end_date"}
#     extra = [k for k in request.query_params.keys() if k not in allowed]
#     if extra:
#         raise HTTPException(status_code=400, detail="잘못된 쿼리 파라미터가 포함되어 있습니다.")

#     # 2) 날짜 문자열을 date로 파싱, 포맷 오류는 400으로 처리
#     sd: Optional[date] = None
#     ed: Optional[date] = None
#     try:
#         if start_date:
#             sd = datetime.fromisoformat(start_date).date()
#         if end_date:
#             ed = datetime.fromisoformat(end_date).date()
#     except ValueError:
#         raise HTTPException(status_code=400, detail="날짜 형식은 YYYY-MM-DD 이어야 합니다.")

#     # 3) 날짜 범위 검사
#     if sd and ed and sd > ed:
#         raise HTTPException(status_code=400, detail="start_date가 end_date 이후일 수 없습니다.")

#     # 4) 실제 아이템 조회
#     if not any([category, color, sd, ed]):
#         items = getAllRobotItems(db)
#     else:
#         items = filterRobotItems(db, category, color, sd, ed)

#     # 5) 결과가 비어 있으면 빈 리스트 + 맞춤 메시지
#     filters: List[str] = []
#     if category:   filters.append(f"카테고리={category}")
#     if color:      filters.append(f"색상={color}")
#     if sd:         filters.append(f"시작일={sd.isoformat()}")
#     if ed:         filters.append(f"종료일={ed.isoformat()}")
#     filter_desc = ", ".join(filters) or "전체"

#     if not items:
#         return ResponseEnvelope(
#             status="success",
#             data=[],
#             message=f"{filter_desc} 조건에 맞는 분실물이 없습니다."
#         )

#     # 6) 정상 응답
#     return ResponseEnvelope(
#         status="success",
#         data=items,
#         message=f"{filter_desc} 조회 성공 (총 {len(items)}건)",
#     )


# 홈화면 바로가기 버튼
@router.get("/shortcut-categories", 
    response_model=ResponseEnvelope[List[ShortcutCategory]],
    summary="바로가기 카테고리 버튼",
    )
def GetShortcutCategory(db: Session = Depends(getDb)):
    categories = db.query(Category).filter(Category.parentId == None).all()
    result = []
    for cat in categories:
        result.append(ShortcutCategory(id=cat.id, title=cat.title, depth=cat.depth))
    return ResponseEnvelope(
                status="success",
                data=result,
                message="바로가기 카테고리 버튼"
            )


# 특정 분실물 상세 조회
@router.get("/detail/{item_id}", 
    response_model=ResponseEnvelope[DetialRobotItemResponse],
    summary="특정 분실물 조회",
    responses={
        404: {"model": ErrorEnvelope, "description": "등록된 분실물이 없습니다."},
    },
    )
def read_item(item_id: int, db: Session = Depends(getDb)):
    item = (
        db.query(Items)
        .options(joinedload(Items.category).joinedload(Category.parent))
        .filter(Items.id == item_id)
        .first()
    )
    if not item:
        raise HTTPException(404, "등록된 분실물이 없습니다.")

    path = getCategoryPath_list(item.category)
    category_tree = buildCategoryTreeFromPath(path)

    item = DetialRobotItemResponse(
                    id=item.id,
                    title=item.title,
                    image_url=item.image_url,
                    category=category_tree,
                    found_location=item.found_location,
                    registered_time=item.registered_time)
    
    return ResponseEnvelope(
                status="success",
                data=item,
                message="상세 조회 성공"
            )
