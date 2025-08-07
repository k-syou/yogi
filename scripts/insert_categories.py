# scripts/insert_categories.py

import sys, os
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sqlalchemy.orm import Session
from app.database.session import SessionLocal
from app.category.model import Category

db: Session = SessionLocal()

# 1차 카테고리 추가
firstDepth = ["스마트폰", "지갑", "이어폰", "시계", "악세사리", "기타"]
firstDepthIds = {}

for title in firstDepth:
  category = Category(title=title, depth=0)
  db.add(category)
  db.flush()  # ID 확보용 (commit 전)
  firstDepthIds[title] = category.id

# 2차 카테고리 (스마트폰 하위)
phone_samsung = Category(title="삼성", depth=1, parentId=firstDepthIds["스마트폰"])
phone_apple = Category(title="애플", depth=1, parentId=firstDepthIds["스마트폰"])
db.add_all([phone_samsung, phone_apple])
db.flush()

# 2차 카테고리 (이어폰 하위)
ear_samsung = Category(title="삼성", depth=1, parentId=firstDepthIds["이어폰"])
ear_apple = Category(title="애플", depth=1, parentId=firstDepthIds["이어폰"])
db.add_all([ear_samsung, ear_apple])
db.flush()

# 2차 카테고리 (지갑 하위)
long_wallet = Category(title="장지갑", depth=1, parentId=firstDepthIds["지갑"])
short_wallet = Category(title="단지갑", depth=1, parentId=firstDepthIds["지갑"])
card_wallet = Category(title="카드지갑", depth=1, parentId=firstDepthIds["지갑"])
db.add_all([long_wallet, short_wallet,card_wallet])
db.flush()

# 2차 카테고리 (시계 하위)
smart_watch = Category(title="스마트 워치", depth=1, parentId=firstDepthIds["시계"])
analog_watch = Category(title="아날로그", depth=1, parentId=firstDepthIds["시계"])
db.add_all([smart_watch, analog_watch])
db.flush()

# 2차 카테고리 (악세사리 하위)
ring_acc = Category(title="반지", depth=1, parentId=firstDepthIds["악세사리"])
earring_acc = Category(title="귀걸이", depth=1, parentId=firstDepthIds["악세사리"])
bracelet_acc = Category(title="팔찌", depth=1, parentId=firstDepthIds["악세사리"])
necklace_acc = Category(title="목걸이", depth=1, parentId=firstDepthIds["악세사리"])
db.add_all([ring_acc, earring_acc,bracelet_acc,necklace_acc])
db.flush()


# 스마트폰 3차 카테고리 - 삼성 하위
samsungSub = ["S23 이상", "S22 이하", "Z폴드", "Z플립", "기타"]
for title in samsungSub:
  db.add(Category(title=title, depth=2, parentId=phone_samsung.id))

# 스마트폰 3차 카테고리 - 애플 하위
appleSub = ["12 이하", "13~15", "16", "pro"]
for title in appleSub:
  db.add(Category(title=title, depth=2, parentId=phone_apple.id))


# 스마트폰 3차 카테고리 - 삼성 하위
samsungSub = ["버즈프로1", "버즈프로2", "버즈프로3"]
for title in samsungSub:
  db.add(Category(title=title, depth=2, parentId=ear_samsung.id))

# 스마트폰 카테고리 - 애플 하위
appleSub = ["에어팟프로", "에어팟3",]
for title in appleSub:
  db.add(Category(title=title, depth=2, parentId=ear_apple.id))
  
# 시계 카테고리 - 스마트워치 하위
appleSub = ["갤럭시 워치", "애플 워치",]
for title in appleSub:
  db.add(Category(title=title, depth=2, parentId=smart_watch.id))
  



# 최종 반영
db.commit()
print("✅ 카테고리 계층 삽입 완료")
