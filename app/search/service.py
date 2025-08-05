from sqlalchemy.orm import Session, joinedload
from sqlalchemy import or_, cast, String
from typing import Optional, List

from app.robot.model import Items
from app.category.model import Category
from app.color.model import Color


# ✅ 전체 카테고리 조회
def getAllCategories(db: Session):
  return db.query(Category).all()


# ✅ 전체 색상 조회
def getAllColors(db: Session):
  return [
    {
      "color_id": color.id,
      "colorName": color.colorName,
      "hexValue": color.hexValue
    }
    for color in db.query(Color).all()
  ]


# ✅ 카테고리 트리 빌드 (프론트용)
def buildCategoryTree(categories: List[Category]):
  categoryDict = {
    cat.id: {
      "category_id": cat.id,
      "title": cat.title,
      "children": []
    } for cat in categories
  }

  root = []
  for cat in categories:
    if cat.parentId:
      parent = categoryDict.get(cat.parentId)
      if parent:
        parent["children"].append(categoryDict[cat.id])
    else:
      root.append(categoryDict[cat.id])

  return root


def collectSubCategoryIds(category: Category) -> List[int]:
  ids = [category.id]
  for child in category.children:
    ids.extend(collectSubCategoryIds(child))
  return ids


def filterItemsByKeyword(
  db: Session,
  keyword: Optional[str] = None
) -> List[Items]:
  query = db.query(Items).options(
    joinedload(Items.category),
    joinedload(Items.color)
  )

  categoryIds = []
  colorIds = []

  if keyword:
    like = f"%{keyword}%"

    # ✅ 1. 키워드 포함된 카테고리들 전부 찾기
    matchedCategories = db.query(Category)\
      .options(joinedload(Category.children))\
      .filter(Category.title.ilike(like)).all()

    for category in matchedCategories:
      categoryIds.extend(collectSubCategoryIds(category))

    # ✅ 2. 키워드 포함된 색상 전부 찾기
    matchedColors = db.query(Color).filter(Color.colorName.ilike(like)).all()
    colorIds = [color.id for color in matchedColors]

    # ✅ 3. 검색 조건 종합
    query = query.filter(
      or_(
        Items.title.ilike(like),
        Items.found_location.ilike(like),
        Items.status.ilike(like),
        cast(Items.registered_time, String).ilike(like),
        Items.categoryId.in_(categoryIds) if categoryIds else False,
        Items.colorId.in_(colorIds) if colorIds else False
      )
    )
  return query.order_by(Items.registered_time.desc()).all()
