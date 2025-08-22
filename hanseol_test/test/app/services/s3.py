import os
import boto3
from typing import Optional

AWS_ACCESS_KEY = os.getenv("AWS_ACCESS_KEY_ID")
AWS_SECRET_KEY = os.getenv("AWS_SECRET_ACCESS_KEY")
AWS_REGION = os.getenv("AWS_DEFAULT_REGION", "ap-northeast-2")
AWS_BUCKET_NAME = os.getenv("AWS_S3_BUCKET")

_s3 = boto3.client(
    "s3",
    aws_access_key_id=AWS_ACCESS_KEY,
    aws_secret_access_key=AWS_SECRET_KEY,
    region_name=AWS_REGION,
)

def s3_url(key: str) -> str:
    return f"https://{AWS_BUCKET_NAME}.s3.{AWS_REGION}.amazonaws.com/{key}"

# Fallback: find latest uploaded capture for given user
# Your project uses folder name "face/" (singular)

def get_latest_capture_for_user(user_name: str, prefix_base: str = "selfie/") -> Optional[dict]:
    prefix = f"{prefix_base}{user_name}_"
    resp = _s3.list_objects_v2(Bucket=AWS_BUCKET_NAME, Prefix=prefix)
    contents = resp.get("Contents") or []
    if not contents:
        return None
    contents.sort(key=lambda o: o["LastModified"])  # ascending
    latest = contents[-1]
    latest_key = latest["Key"]
    return {"key": latest_key, "url": s3_url(latest_key)}