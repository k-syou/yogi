# service.py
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

# ✅ 카테고리 트리 빌드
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

# ✅ 하위 카테고리 재귀 수집
def collectSubCategoryIds(category: Category) -> List[int]:
  ids = [category.id]
  for child in category.children:
    ids.extend(collectSubCategoryIds(child))
  return ids

# ✅ 트리 필터링 (검색 결과에 해당하는 category만 남기기)
def filterTree(tree, usedIds: set):
  result = []

  for node in tree:
    filteredChildren = filterTree(node["children"], usedIds)
    if node["category_id"] in usedIds or filteredChildren:
      result.append({
        "category_id": node["category_id"],
        "title": node["title"],
        "children": filteredChildren
      })

  return result

# ✅ 필터링된 분실물 조회
def filterItemsByKeyword(
  db: Session,
  keyword: Optional[str] = None,
  category: Optional[str] = None,
  color: Optional[str] = None
) -> List[Items]:
  query = db.query(Items).options(
    joinedload(Items.category),
    joinedload(Items.color)
  )

  filters = []

  # 🔍 키워드 필터
  if keyword:
    like = f"%{keyword}%"

    matchedCategories = db.query(Category)\
      .options(joinedload(Category.children))\
      .filter(Category.title.ilike(like)).all()
    categoryIds = []
    for cat in matchedCategories:
      categoryIds.extend(collectSubCategoryIds(cat))

    matchedColors = db.query(Color).filter(Color.colorName.ilike(like)).all()
    colorIds = [c.id for c in matchedColors]

    filters.append(
      or_(
        Items.title.ilike(like),
        Items.found_location.ilike(like),
        Items.status.ilike(like),
        cast(Items.registered_time, String).ilike(like),
        Items.categoryId.in_(categoryIds) if categoryIds else False,
        Items.colorId.in_(colorIds) if colorIds else False
      )
    )

  # 📂 카테고리 필터
  if category:
    matchedCategories = db.query(Category)\
      .options(joinedload(Category.children))\
      .filter(Category.title == category).all()

    if matchedCategories:
      subIds = []
      for cat in matchedCategories:
        subIds.extend(collectSubCategoryIds(cat))
      subIds = list(set(subIds))
      filters.append(Items.categoryId.in_(subIds))
    else:
      return []  # 없으면 검색 결과 없음

  # 🎨 색상 필터
  if color:
    colorEntity = db.query(Color).filter(Color.colorName == color).first()
    if colorEntity:
      filters.append(Items.colorId == colorEntity.id)
    else:
      return []

  if filters:
    query = query.filter(*filters)

  return query.order_by(Items.registered_time.desc()).all()
