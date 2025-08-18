import json
import os
import sys
from datetime import datetime

sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

from sqlalchemy.orm import Session
from app.database.session import SessionLocal
from app.robot.model import RobotItem

def load_and_insert_items():
    db: Session = SessionLocal()

    json_path = os.path.join(os.path.dirname(__file__), "robot_items_dummy.json")
    with open(json_path, "r", encoding="utf-8") as f:
        data = json.load(f)

    for entry in data:
        item = RobotItem(
            category=entry["category"],
            subcategory_big=entry["subcategory_big"],
            subcategory_small=entry["subcategory_small"],
            color=entry["color"],
            image_url=entry["image_url"],
            slot_id=entry["slot_id"],
            status=entry["status"],
            found_location=entry["found_location"],
            registered_time=datetime.fromisoformat(entry["registered_time"])
        )
        db.add(item)

    db.commit()
    db.close()
    print("JSON 데이터 30건이 DB에 성공적으로 삽입되었습니다.")

if __name__ == "__main__":
    load_and_insert_items()
