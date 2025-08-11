# app/search/service.py
from sqlalchemy.orm import Session, joinedload
from sqlalchemy import or_, cast, String, case
from typing import Optional, List

from app.robot.model import Items
from app.category.model import Category
from app.color.model import Color

def getAllCategories(db: Session) -> List[Category]:
  return db.query(Category).all()

def getAllColors(db: Session):
  return [
    {"id": c.id, "colorName": c.colorName, "hexValue": c.hexValue}
    for c in db.query(Color).all()
  ]

def collectSubCategoryIds(category: Category) -> List[int]:
  ids = [category.id]
  for child in category.children:
    ids.extend(collectSubCategoryIds(child))
  return ids

def filterItemsByKeyword(
  db: Session,
  queryStr: Optional[str] = None,
  categoryId: Optional[int] = None,
  colorIds: Optional[List[int]] = None
) -> List[Items]:
  query = db.query(Items).options(
    joinedload(Items.category),
    joinedload(Items.color)
  )

  filters = []

  # 1) 키워드 검색 (조건을 동적으로만 추가: False 같은 리터럴 안 넣음)
  if queryStr:
    like = f"%{queryStr}%"

    # 카테고리명으로 매칭된 하위 카테고리 id들
    matchedCategories = db.query(Category).options(
      joinedload(Category.children)
    ).filter(
      Category.title.ilike(like)
    ).all()
    matchedCategoryIds: List[int] = []
    for cat in matchedCategories:
      matchedCategoryIds.extend(collectSubCategoryIds(cat))

    # 색상명 매칭 id들
    matchedColors = db.query(Color).filter(Color.colorName.ilike(like)).all()
    matchedColorIds = [c.id for c in matchedColors]

    orConds = [
      Items.title.ilike(like),
      Items.foundLocation.ilike(like),
      Items.status.ilike(like),
      cast(Items.registeredDate, String).ilike(like),
    ]
    if matchedCategoryIds:
      orConds.append(Items.categoryId.in_(matchedCategoryIds))
    if matchedColorIds:
      orConds.append(Items.colorId.in_(matchedColorIds))

    filters.append(or_(*orConds))

  # 2) 카테고리 필터 (없는 id가 들어오면 필터를 추가하지 않음)
  if categoryId is not None:
    category = db.query(Category).filter(Category.id == categoryId).first()
    if category:
      subIds = collectSubCategoryIds(category)
      filters.append(Items.categoryId.in_(subIds))

  # 3) 색상 필터 (유효한 id만 사용)
  if colorIds:
    validColorIds = [row[0] for row in db.query(Color.id).filter(Color.id.in_(colorIds)).all()]
    if validColorIds:
      filters.append(Items.colorId.in_(validColorIds))

  if filters:
    query = query.filter(*filters)

  # 상태 정렬: 보관중(0) → 수령중(1) → 수령완료(2) → 기타(3), 같은 상태는 최신 등록일 우선
  statusOrder = case(
    (Items.status == "보관중", 0),
    (Items.status == "수령중", 1),
    (Items.status == "수령완료", 2),
    else_=3
  )

  return query.order_by(statusOrder, Items.registeredDate.desc()).all()

def buildCategoryChain(allCategories: List[Category], categoryId: Optional[int]):
  categoryMap = {cat.id: cat for cat in allCategories}

  def buildUpwardChain(catId):
    cat = categoryMap.get(catId)
    if not cat:
      return None
    node = {"id": cat.id, "title": cat.title, "children": []}
    if cat.parentId:
      parent = buildUpwardChain(cat.parentId)
      if parent:
        parent["children"].append(node)
        return parent
    return node

  return buildUpwardChain(categoryId)
