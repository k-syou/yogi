from fastapi import APIRouter, UploadFile, File, Query, Depends, Form
from fastapi.responses import JSONResponse, FileResponse
from sqlalchemy.orm import Session
from app.database.session import getDb
from app.color.service import getAllColors
from datetime import datetime
from ultralytics import YOLO
import cv2, tempfile, shutil, os, re
import numpy as np
from typing import Optional
from app.detection.service import to_items
import httpx
import json

router = APIRouter()

# S3 클라이언트: 하나로 통일 (예: _s3만 사용)
import boto3

SERVER1_BASE   = os.getenv("SERVER1_API_BASE", "https://www.yo9i.store")
SERVER1_PATH   = os.getenv("SERVER1_ITEMS_BULK_PATH", "/api/v1/item/bulk")
AWS_BUCKET_NAME = os.getenv("AWS_S3_BUCKET")
AWS_REGION = os.getenv("AWS_DEFAULT_REGION", "ap-northeast-2")
_s3 = boto3.client("s3", region_name=AWS_REGION)

# 기존에 쓰던 전역 모델/함수/상수 사용
model = YOLO("/app/best_yolos.pt")

VALID_CLASSES = [
    "airpods","galaxy_buds","galaxy_s_20_22","galaxy_s_23_plus",
    "iphone_16_up","iphone_basic_11_12","iphone_basic_13_15",
    "iphone_pro","z_flip","z_fold"
]

def s3_url(key: str) -> str:
    return f"https://{AWS_BUCKET_NAME}.s3.{AWS_REGION}.amazonaws.com/{key}"

def get_latest_product_for_user(user_name: str, prefix_base: str = "product/") -> Optional[dict]:
    prefix = f"{prefix_base}{user_name}_"
    resp = _s3.list_objects_v2(Bucket=AWS_BUCKET_NAME, Prefix=prefix)
    contents = resp.get("Contents") or []
    if not contents:
        return None
    contents.sort(key=lambda o: o["LastModified"])
    latest = contents[-1]
    latest_key = latest["Key"]
    return {"key": latest_key, "url": s3_url(latest_key)}

# URL → Key 추출 (정규 URL, 가속/정규 도메인, 프리사인 모두 허용)
_S3_KEY_RE = re.compile(r"s3\.[^/]+\.amazonaws\.com/(.+)$")
def _extract_key_from_url(url_or_key: str) -> str:
    # 이미 key 형태로 들어오면 그대로
    if "/" not in url_or_key or url_or_key.startswith(("product/","selfie/","face/")):
        return url_or_key
    # 정규 S3 URL
    # https://{bucket}.s3.{region}.amazonaws.com/{key}
    try:
        after_domain = url_or_key.split(".amazonaws.com/", 1)[1]
        return after_domain
    except Exception:
        pass
    # 쿼리스트링 제거
    if "?" in url_or_key:
        base = url_or_key.split("?", 1)[0]
        if ".amazonaws.com/" in base:
            return base.split(".amazonaws.com/", 1)[1]
    # 최후: 그대로 반환(키일 수도 있음)
    return url_or_key

def get_dominant_color(image, k=4):
    from sklearn.cluster import KMeans
    image = cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
    pixels = image.reshape((-1, 3))
    km = KMeans(n_clusters=k, n_init="auto")
    km.fit(pixels)
    counts = np.bincount(km.labels_)
    dom_color = km.cluster_centers_[np.argmax(counts)]
    return tuple(map(int, dom_color))

def get_nearest_color_name(rgb, color_list):
    def hex_to_rgb(hexv):
        h = hexv.lstrip('#')
        return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))
    min_dist, nearest = float('inf'), None
    for c in color_list:
        db_rgb = hex_to_rgb(c.hexValue)
        dist = np.linalg.norm(np.array(db_rgb) - np.array(rgb))
        if dist < min_dist:
            min_dist, nearest = dist, c
    return nearest.colorName, nearest.hexValue

# 하드웨어 매니저 주입(네 프로젝트 구조에 맞게 import)
from app.websocket.manager import manager


@router.post("/command/detection")
async def detect_product_for_user(
    device_id: str = Form(...),
    user_name: str = Form("testuser"),
    conf: float = Form(0.1),
    db: Session = Depends(getDb),
):
    # 1) 최신 S3 이미지 찾기
    latest = get_latest_product_for_user(user_name, "product/")
    if not latest:
        return JSONResponse(status_code=404, content={"ok": False, "reason": "no product capture in S3"})
    key = latest["key"]
    captured_url = latest["url"]

    temp_path = None
    try:
        # 2) 다운로드
        with tempfile.NamedTemporaryFile(delete=False, suffix=".jpg") as tmp:
            _s3.download_fileobj(AWS_BUCKET_NAME, key, tmp)
            temp_path = tmp.name

        # 3) YOLO
        results = model.predict(temp_path, conf=conf, save=False)
        img = cv2.imread(temp_path)
        if img is None:
            return JSONResponse(status_code=500, content={"ok": False, "reason": "failed to read downloaded image"})

        # 4) 박스 정리
        color_list = getAllColors(db)
        boxes_json = []
        for box, cls, confScore in zip(results[0].boxes.xyxy, results[0].boxes.cls, results[0].boxes.conf):
            x1, y1, x2, y2 = map(int, box)
            label = model.names[int(cls)]
            if label == "airpods":
                # galaxy_buds의 classId 찾기
                gb_id = next((i for i, name in model.names.items() if name == "galaxy_buds"), int(cls))
                cls = gb_id
                label = "galaxy_buds"
            
            color_info = None
            if label in VALID_CLASSES:
                cropped = img[y1:y2, x1:x2]
                if cropped.size != 0 and cropped.shape[0] > 10 and cropped.shape[1] > 10:
                    dom_rgb = get_dominant_color(cropped)
                    color_name, hex_value = get_nearest_color_name(dom_rgb, color_list)
                    color_info = {"colorName": color_name, "hexValue": hex_value, "dominantRGB": dom_rgb}

            b = {
                "classId": int(cls),
                "class": label,
                "confidence": float(confScore),
                "bbox": [x1, y1, x2, y2],
                "imageUrl": captured_url,
                "s3Key": key,
            }
            if color_info:
                b.update(color_info)
            boxes_json.append(b)

        items_payload = to_items(
            boxes_json,
            color_list=color_list,
            found_location="Multicampus 8F Lounge",
        )
        

        for it in items_payload:
            it["registeredDate"] = datetime.now().strftime("%Y-%m-%d")
            it["imageUrl"] = captured_url
            it["slotId"] = 1
            it["robotNumber"] = 1
        
        body = {"items": items_payload}
        print("[DEBUG] Sending to server1:", json.dumps(body, ensure_ascii=False, indent=2))
        
        url = f"{SERVER1_BASE.rstrip('/')}/{SERVER1_PATH.lstrip('/')}"
        with httpx.Client(timeout=30.0) as client:
            resp = client.post(url, json=body)

        
        if resp.status_code >= 300:
            return JSONResponse(status_code=resp.status_code, content={
                "ok": False,
                "reason": "server1 rejected",
                "server1_body": resp.text
            })
        
        return JSONResponse(content={
            "ok": True,
            "captured_url": captured_url,
            "forwarded_to": url,
            "items_count": len(items_payload),
            "server1_result": resp.json()
        })
        
    finally:
        if temp_path and os.path.exists(temp_path):
            try:
                os.remove(temp_path)
            except:
                pass
            
            
'''
@router.post("/command/detection")
async def detect_product_for_user(
    device_id: str = Form(...),
    user_name: str = Form("testuser"),
    conf: float = Form(0.3),
    db: Session = Depends(getDb),
):
    # 1) 하드웨어 캡처 요청 단계 생략
    # cap = await manager.send_command_and_wait(...)
    # if cap.get("type") != "captured":
    #     return JSONResponse(status_code=502, content={"ok": False, "reason": f"unexpected: {cap}"})

    # 2) 바로 최신 S3 이미지 가져오기
    latest = get_latest_product_for_user(user_name, "product/")
    if not latest:
        return JSONResponse(status_code=404, content={"ok": False, "reason": "no product capture in S3"})
    key = latest["key"]
    captured_url = latest["url"]

    # 3) S3에서 임시파일 다운로드
    temp_path = None
    try:
        with tempfile.NamedTemporaryFile(delete=False, suffix=".jpg") as tmp:
            _s3.download_fileobj(AWS_BUCKET_NAME, key, tmp)
            temp_path = tmp.name

        # 4) YOLO 추론
        results = model.predict(temp_path, conf=conf, save=False)
        img = cv2.imread(temp_path)
        if img is None:
            return JSONResponse(status_code=500, content={"ok": False, "reason": "failed to read downloaded image"})

        color_list = getAllColors(db)
        boxes_json = []
        for box, cls, confScore in zip(results[0].boxes.xyxy, results[0].boxes.cls, results[0].boxes.conf):
            x1, y1, x2, y2 = map(int, box)
            label = model.names[int(cls)]
            color_info = None
            if label in VALID_CLASSES:
                cropped = img[y1:y2, x1:x2]
                if cropped.size != 0 and cropped.shape[0] > 10 and cropped.shape[1] > 10:
                    dom_rgb = get_dominant_color(cropped)
                    color_name, hex_value = get_nearest_color_name(dom_rgb, color_list)
                    color_info = {
                        "colorName": color_name,
                        "hexValue": hex_value,
                        "dominantRGB": dom_rgb
                    }

            box_dict = {
                "classId": int(cls),
                "class": label,
                "confidence": float(confScore),
                "bbox": [x1, y1, x2, y2]
            }
            if color_info:
                box_dict.update(color_info)
            boxes_json.append(box_dict)



        return JSONResponse(content={"ok": True, "captured_url": captured_url, "detections": boxes_json})

    finally:
        if temp_path and os.path.exists(temp_path):
            try:
                os.remove(temp_path)
            except:
                pass

'''
'''
@router.post("/command/detection")
async def detect_product_for_user(
    device_id: str = Form(...),
    user_name: str = Form("testuser"),
    conf: float = Form(0.3),
    db: Session = Depends(getDb),
):
    # 1) 하드웨어 product 캡처 요청
    cap = await manager.send_command_and_wait(
        device_id,
        {"payload": {"cmd": "product", "code": 5, "user": user_name, "suggest": f"{user_name}_product"}},
        timeout=30.0
    )
    if cap.get("type") != "captured":
        return JSONResponse(status_code=502, content={"ok": False, "reason": f"unexpected: {cap}"})

    # 2) S3 key/url 결정 (filename 있으면 우선 사용, 없으면 최신)
    fn = cap.get("filename")
    if fn:
        # filename이 url인지 key인지 모두 허용
        key = _extract_key_from_url(fn)
        if not key.startswith("product/"):
            # 하드웨어가 순수 파일명만 보낸 경우 product/ 접두 붙여줌
            key = f"product/{key}"
        captured_url = s3_url(key)
    else:
        latest = get_latest_product_for_user(user_name, "product/")
        if not latest:
            return JSONResponse(status_code=404, content={"ok": False, "reason": "no product capture in S3"})
        key = latest["key"]
        captured_url = latest["url"]

    # 3) S3에서 임시파일로 다운로드
    temp_path = None
    try:
        with tempfile.NamedTemporaryFile(delete=False, suffix=".jpg") as tmp:
            _s3.download_fileobj(AWS_BUCKET_NAME, key, tmp)
            temp_path = tmp.name

        # 4) YOLO 추론
        results = model.predict(temp_path, conf=conf, save=False)
        img = cv2.imread(temp_path)
        if img is None:
            return JSONResponse(status_code=500, content={"ok": False, "reason": "failed to read downloaded image"})

        color_list = getAllColors(db)
        boxes_json = []
        for box, cls, confScore in zip(results[0].boxes.xyxy, results[0].boxes.cls, results[0].boxes.conf):
            x1, y1, x2, y2 = map(int, box)
            label = model.names[int(cls)]
            color_info = None
            if label in VALID_CLASSES:
                cropped = img[y1:y2, x1:x2]
                if cropped.size != 0 and cropped.shape[0] > 10 and cropped.shape[1] > 10:
                    dom_rgb = get_dominant_color(cropped)
                    color_name, hex_value = get_nearest_color_name(dom_rgb, color_list)
                    color_info = {
                        "colorName": color_name,
                        "hexValue": hex_value,
                        "dominantRGB": dom_rgb
                    }

            box_dict = {
                "classId": int(cls),
                "class": label,
                "confidence": float(confScore),
                "bbox": [x1, y1, x2, y2]
            }
            if color_info:
                box_dict.update(color_info)
            boxes_json.append(box_dict)

        return JSONResponse(content={"ok": True, "captured_url": captured_url, "detections": boxes_json})

    finally:
        if temp_path and os.path.exists(temp_path):
            try:
                os.remove(temp_path)
            except:
                pass
                
'''
