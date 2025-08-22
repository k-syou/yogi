# scripts/s3_worker.py
import os, json, tempfile, boto3
from app.database.session import SessionLocal
from app.detection.service import detect_file, to_items  # 검출+포맷 재사용

SQS_URL = os.getenv("SQS_URL")
BUCKET = os.getenv("AWS_S3_BUCKET")
REGION = os.getenv("AWS_DEFAULT_REGION", "ap-northeast-2")

s3 = boto3.client("s3", region_name=REGION)
sqs = boto3.client("sqs", region_name=REGION)

def download_s3_object(bucket, key):
    fd, path = tempfile.mkstemp(suffix=os.path.splitext(key)[1] or ".jpg")
    os.close(fd)
    s3.download_file(bucket, key, path)
    return path

def handle_record(rec):
    s3info = rec["s3"]
    bucket = s3info["bucket"]["name"]
    key = s3info["object"]["key"]

    if not key.startswith("product/"):
        return

    path = download_s3_object(bucket, key)
    db = SessionLocal()
    try:
        boxes = detect_file(path, db, conf=0.3)
        items = to_items(boxes)

        # 여기서 items를 바로 다른 서버/프론트로 전송
        print("[worker] Detected items:", items)

        # 예시: 내부 API로 전송
        # import httpx
        # httpx.post("http://your-admin-api/save_detected", json={"results": items})

    finally:
        db.close()
        try:
            os.remove(path)
        except:
            pass

def main_loop():
    while True:
        resp = sqs.receive_message(
            QueueUrl=SQS_URL,
            MaxNumberOfMessages=5,
            WaitTimeSeconds=20,
            VisibilityTimeout=300
        )
        print(resp)
        for msg in resp.get("Messages", []):
            body = json.loads(msg["Body"])
            for record in body.get("Records", []):
                handle_record(record)
            sqs.delete_message(
                QueueUrl=SQS_URL,
                ReceiptHandle=msg["ReceiptHandle"]
            )
