# scripts/s3_worker.py
import os, sys, json, tempfile, boto3, traceback, io
from pathlib import Path
from PIL import Image, ImageDraw
from datetime import datetime
import logging

from app.database.session import SessionLocal  # detect_file이 DB 세션 필요하면 유지
from app.detection.service import detect_file, to_items  # 기존 감지 함수

# ---------- 로깅 ----------
logging.basicConfig(
    level=os.getenv("LOG_LEVEL", "INFO"),
    format="%(asctime)s [%(levelname)s] %(message)s",
    stream=sys.stdout
)
log = logging.getLogger("s3_worker")

# ---------- 환경 ----------
SQS_URL = os.getenv("SQS_URL")
BUCKET = os.getenv("AWS_S3_BUCKET")
REGION = os.getenv("AWS_DEFAULT_REGION", "ap-northeast-2")
if not SQS_URL or not BUCKET:
    log.error("SQS_URL/AWS_S3_BUCKET 미설정"); sys.exit(1)

sqs = boto3.client("sqs", region_name=REGION)
s3  = boto3.client("s3", region_name=REGION)

# ---------- S3 helper ----------
def upload_bytes(key, data: bytes, content_type="application/octet-stream"):
    s3.put_object(Bucket=BUCKET, Key=key, Body=data, ContentType=content_type)
    return f"s3://{BUCKET}/{key}"

def _download_to_tmp(bucket: str, key: str) -> str:
    fd, tmp_path = tempfile.mkstemp(suffix=Path(key).suffix)
    os.close(fd)
    s3.download_file(bucket, key, tmp_path)
    return tmp_path

# ---------- 감지 결과 저장 ----------
def save_detection(upload_key: str, items: list, orig_image_path: str):
    # 1) JSON 업로드
    meta_key = f"detections/{Path(upload_key).stem}.json"
    meta_data = {
        "upload_key": upload_key,
        "item_count": len(items),
        "items": items
    }
    upload_bytes(
        meta_key,
        json.dumps(meta_data, ensure_ascii=False, indent=2).encode(),
        content_type="application/json"
    )

    # 2) 시각화 이미지 업로드
    img = Image.open(orig_image_path).convert("RGB")
    drw = ImageDraw.Draw(img)
    for it in items:
        x1, y1, x2, y2 = it["bbox"]
        drw.rectangle([x1, y1, x2, y2], outline="red", width=3)
        drw.text((x1, max(0, y1 - 12)), f'{it["label"]}:{it["conf"]:.2f}', fill="red")

    buf = io.BytesIO()
    img.save(buf, format="JPEG")
    viz_key = f"detections/{Path(upload_key).stem}_viz.jpg"
    upload_bytes(viz_key, buf.getvalue(), content_type="image/jpeg")

    return {"json": meta_key, "viz": viz_key}

# ---------- 메시지 처리 ----------
def handle_message(msg_body: dict):
    """
    msg_body 예시 (S3 Put Event → SQS):
    {
      "Records": [
        {"s3": {"bucket": {"name": "버킷명"},
                "object": {"key": "uploads/20250812/xxxx.jpg"}}}
      ]
    }
    """
    db = SessionLocal()  # detect_file이 DB 세션을 쓴다면 유지
    try:
        # 1) S3 키 추출
        rec = msg_body["Records"][0]
        bucket = rec["s3"]["bucket"]["name"]
        key    = rec["s3"]["object"]["key"]
        log.info(f"[worker] S3 object: s3://{bucket}/{key}")

        # 2) 원본 다운로드
        tmp_path = _download_to_tmp(bucket, key)

        # 3) 감지 실행
        boxes = detect_file(tmp_path, db, conf=0.3)
        items = to_items(boxes)
        log.info(f"[worker] Detected items: {len(items)}")

        # 4) S3 detections/에 결과 저장
        result = save_detection(upload_key=key, items=items, orig_image_path=tmp_path)
        log.info(f"[worker] Detection results saved: {result}")

    except Exception as e:
        log.error(f"[worker] Error: {e}\n{traceback.format_exc()}")
        raise
    finally:
        db.close()

# ---------- 메인 루프 ----------
def main_loop():
    while True:
        resp = sqs.receive_message(
            QueueUrl=SQS_URL,
            MaxNumberOfMessages=10,
            WaitTimeSeconds=10,
            VisibilityTimeout=60
        )
        for m in resp.get("Messages", []):
            receipt = m["ReceiptHandle"]
            try:
                body = json.loads(m["Body"])
                # SNS → SQS 구조면 Body 안에 또 JSON
                if "Message" in body and isinstance(body["Message"], str):
                    body = json.loads(body["Message"])

                handle_message(body)
                sqs.delete_message(QueueUrl=SQS_URL, ReceiptHandle=receipt)
            except Exception:
                log.exception("[worker] message failed")


