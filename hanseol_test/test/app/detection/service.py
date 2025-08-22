# app/detection/service.py
from typing import Any, Dict, List, Optional
from ultralytics import YOLO
import cv2, numpy as np, tempfile, os, shutil
from sklearn.cluster import KMeans
from app.color.service import getAllColors


model = YOLO("/app/best_yolos.pt")

VALID_CLASSES = [
    "airpods","galaxy_buds","galaxy_s_20_22","galaxy_s_23_plus","iphone_16_up",
    "iphone_basic_11_12","iphone_basic_13_15","iphone_pro","z_flip","z_fold"
]

def _get_dominant_color(image, k=4):
    image = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
    pixels = image.reshape((-1, 3))
    km = KMeans(n_clusters=k)
    km.fit(pixels)
    counts = np.bincount(km.labels_)
    dom_color = km.cluster_centers_[np.argmax(counts)]
    return tuple(map(int, dom_color))

def _nearest_color_name(rgb, color_list):
    def hex_to_rgb(hexv):
        h = hexv.lstrip('#'); return tuple(int(h[i:i+2], 16) for i in (0,2,4))
    import numpy as np
    min_d, nearest = float("inf"), None
    for c in color_list:
        d = np.linalg.norm(np.array(hex_to_rgb(c.hexValue)) - np.array(rgb))
        if d < min_d: min_d, nearest = d, c
    return nearest.colorName, nearest.hexValue

def detect_file(path: str, db, conf: float = 0.1) -> List[Dict[str, Any]]:
    results = MODEL.predict(path, conf=conf, save=False)
    classNames = MODEL.names
    img = cv2.imread(path)
    boxesJson = []
    color_list = getAllColors(db)

    for box, cls, confScore in zip(results[0].boxes.xyxy, results[0].boxes.cls, results[0].boxes.conf):
        x1, y1, x2, y2 = map(int, box)
        label = f"{classNames[int(cls)]}"
        label = model.names[int(cls)]
        if label == "airpods":
            # galaxy_buds의 classId 찾기
            gb_id = next((i for i, name in model.names.items() if name == "galaxy_buds"), int(cls))
            cls = gb_id
            label = "galaxy_buds"
        entry = {
            "classId": int(cls),
            "class": label,
            "confidence": float(confScore),
            "bbox": [x1, y1, x2, y2]
        }
        if label in VALID_CLASSES:
            cropped = img[y1:y2, x1:x2]
            if cropped.size and cropped.shape[0] > 10 and cropped.shape[1] > 10:
                dom_rgb = _get_dominant_color(cropped)
                cname, hexv = _nearest_color_name(dom_rgb, color_list)
                entry.update({"colorName": cname, "hexValue": hexv, "dominantRGB": dom_rgb})
        boxesJson.append(entry)
    return boxesJson

from datetime import datetime


# 안전하게 속성/키를 얻는 헬퍼
def _get_value(obj, candidates: List[str]):
    # 1) ORM attribute 우선
    for k in candidates:
        if hasattr(obj, k):
            v = getattr(obj, k)
            if v is not None:
                return v
    # 2) dict 지원
    if isinstance(obj, dict):
        for k in candidates:
            if k in obj and obj[k] is not None:
                return obj[k]
    return None

def _build_color_index(color_list) -> dict:
    """
    color_list: ORM 객체들(Color) 또는 dict들의 리스트 모두 지원.
    컬럼명 후보:
      - id: ["id", "colorId", "color_id"]
      - name: ["name", "colorName", "color_name", "label"]
    필요하면 아래 후보에 네 실제 컬럼명을 추가해.
    """
    idx = {}
    for c in color_list:
        cid = _get_value(c, ["id", "colorId", "color_id"])
        name = _get_value(c, ["name", "colorName", "color_name", "label"])
        if cid is None or not name:
            # 컬럼명이 다르면 여기 후보 리스트를 추가해
            continue
        idx[str(name).strip().lower()] = int(cid)
    return idx

def to_items(
    boxes: List[Dict[str, Any]],
    color_list,
    found_location: str = "Multicampus 8F Lounge",
    registered_time: Optional[str] = None,
    default_color_id: int = 1,
) -> List[Dict[str, Any]]:
    if registered_time is None:
        registered_time = datetime.now().strftime("%Y-%m-%d")

    color_idx = _build_color_index(color_list)

    items: List[Dict[str, Any]] = []
    for box in boxes:
        color_name_raw = box.get("colorName") or box.get("color") or ""
        color_key = str(color_name_raw).strip().lower()
        color_id = color_idx.get(color_key, default_color_id)

        items.append({
            "title": f'{box["class"]} {box.get("colorName")} {found_location}',
            "foundLocation": found_location,
            "registeredDate": registered_time,
            "status": "보관중",
            "categoryId": int(box["classId"]),
            "colorId": int(color_id),
            # 필요시 추가 필드:
            # "imageUrl": box.get("imageUrl"),
            # "s3Key": box.get("s3Key"),
            # "confidence": box.get("confidence"),
        })
    return items

'''
def to_items(boxes: List[Dict[str, Any]],
             found_location: str = "Multicampus 8F Lounge",
             registered_time: str | None = None) -> List[Dict[str, Any]]:
    if registered_time is None:
        registered_time = datetime.now().strftime("%Y-%m-%d")

    items = []
    for idx, box in enumerate(boxes, start=1):
        items.append({
            # "itemId": idx,
            "title": f'{box["class"]} {box.get("colorName")} {found_location}',
            "foundLocation": found_location,
            "registeredDate": registered_time,
            "status": "보관중",
            "categoryId": box["classId"],
            "colorId": 1,
            # Color 테이블에서 colorName 속성이 동일한 열 찾아서 id 값 넣어야함
        })
    return items
'''