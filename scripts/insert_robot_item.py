import sys
import os
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

from sqlalchemy.orm import Session
from app.database.session import SessionLocal
from app.robot.model import RobotItem
from datetime import datetime, timedelta

def insertRobotItem():
  db: Session = SessionLocal()

  eightDaysAgo = datetime.utcnow() - timedelta(days=8)

  item = RobotItem(
    category="스마트폰",
    subcategory_big="전자기기",
    subcategory_small="아이폰",
    color="흰색",
    image_url="http://example.com/iphone.jpg",
    slot_id=3,
    status="보관중",
    found_location="지하철 역사",
    registered_time=eightDaysAgo  # ✅ 8일 전 날짜
  )

  db.add(item)
  db.commit()
  db.close()
  print("✅ 8일 전 등록된 robot_item 1건이 추가되었습니다.")

if __name__ == "__main__":
  insertRobotItem()
