# =============================
# app/services/verify.py
# =============================
# DeepFace-based verification adapted to your current project
# app/services/verify.py
from typing import Tuple
import os, re, boto3, asyncio
from deepface import DeepFace

AWS_REGION = os.getenv("AWS_DEFAULT_REGION", "ap-northeast-2")
AWS_BUCKET = os.getenv("AWS_S3_BUCKET")
AWS_ACCESS_KEY = os.getenv("AWS_ACCESS_KEY_ID")
AWS_SECRET_KEY = os.getenv("AWS_SECRET_ACCESS_KEY")

_s3 = boto3.client(
    "s3",
    region_name=AWS_REGION,
    aws_access_key_id=AWS_ACCESS_KEY,
    aws_secret_access_key=AWS_SECRET_KEY,
)

def _to_key(s3_url_or_key: str) -> str:
    m = re.search(r"amazonaws.com/(.+)", s3_url_or_key)
    return m.group(1) if m else s3_url_or_key

def _download_to_tmp(s3_url_or_key: str, tmp_path: str) -> str:
    key = _to_key(s3_url_or_key)
    _s3.download_file(AWS_BUCKET, key, tmp_path)
    return tmp_path

def get_registered_idcard_url(user_name: str) -> str:
    return f"https://{AWS_BUCKET}.s3.{AWS_REGION}.amazonaws.com/face/{user_name}_idface.jpg"

async def verify_faces(registered_url: str, captured_url: str) -> Tuple[bool, float]:
    id_tmp  = f"/tmp/verify_{os.getpid()}_id.jpg"
    cap_tmp = f"/tmp/verify_{os.getpid()}_cap.jpg"
    _download_to_tmp(registered_url, id_tmp)
    _download_to_tmp(captured_url,  cap_tmp)

    def _run():
        res = DeepFace.verify(id_tmp, cap_tmp, model_name="Facenet", detector_backend="opencv")
        return bool(res.get("verified", False)), float(res.get("distance", 0) or 0)

    try:
        verified, distance = await asyncio.to_thread(_run)
        return verified, distance
    finally:
        for p in (id_tmp, cap_tmp):
            try: os.remove(p)
            except Exception: pass
