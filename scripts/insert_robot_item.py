import os
import json
from datetime import datetime
from sqlalchemy.orm import Session
from app.database.session import SessionLocal
from app.robot.model import Items

def insert_items_from_id_json():
  db: Session = SessionLocal()

  json_path = os.path.join(os.path.dirname(__file__), "robot_items_dummy.json")
  with open(json_path, "r", encoding="utf-8") as f:
    data = json.load(f)

  for entry in data:
    item = Items(
      title=entry["title"],
      category=entry["category"],
      color=entry["color"],
      image_url=entry["image_url"],
      slot_id=entry["slot_id"],
      status=entry["status"],
      found_location=entry["found_location"],
      registered_time=datetime.strptime(entry["registered_time"], "%Y-%m-%d").date(),
      robot_number=entry["robot_number"],
      categoryId=entry["categoryId"],
      colorId=entry["colorId"],
      robotNumberId=None,   # 연결 예정 시 설정
      extra_info=None
    )
    db.add(item)

  db.commit()
  db.close()
  print("✅ robot items inserted with ID-based JSON")

if __name__ == "__main__":
  insert_items_from_id_json()