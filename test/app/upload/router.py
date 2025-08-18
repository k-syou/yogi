import os
import boto3
import mimetypes
from fastapi import APIRouter, File, UploadFile
from fastapi.responses import JSONResponse

from dotenv import load_dotenv
load_dotenv()

AWS_ACCESS_KEY = os.getenv("AWS_ACCESS_KEY_ID")
AWS_SECRET_KEY = os.getenv("AWS_SECRET_ACCESS_KEY")
AWS_REGION = os.getenv("AWS_DEFAULT_REGION", "ap-northeast-2")
AWS_BUCKET_NAME = os.getenv("AWS_S3_BUCKET")

def upload_file_to_s3(file_obj, filename, folder="", content_type=None):
    s3 = boto3.client(
        "s3",
        aws_access_key_id=AWS_ACCESS_KEY,
        aws_secret_access_key=AWS_SECRET_KEY,
        region_name=AWS_REGION
    )
    key = f"{folder}/{filename}" if folder else filename
    extra_args = {}
    if content_type:
        extra_args["ContentType"] = content_type

    s3.upload_fileobj(file_obj, AWS_BUCKET_NAME, key, ExtraArgs=extra_args)
    file_url = f"https://{AWS_BUCKET_NAME}.s3.{AWS_REGION}.amazonaws.com/{key}"
    return file_url

router = APIRouter(
    prefix="/api/v1/upload",
    tags=["Upload"]
)

@router.post("/upload_face")
async def upload_face(file: UploadFile = File(...)):
    file.file.seek(0)
    content_type, _ = mimetypes.guess_type(file.filename)
    # 기본값 처리(혹시 확장자가 없으면)
    if not content_type:
        content_type = "application/octet-stream"
    s3_url = upload_file_to_s3(file.file, file.filename, "face", content_type)
    return JSONResponse(content={"status": "ok", "filename": file.filename, "url": s3_url})

@router.post("/upload_product")
async def upload_product(file: UploadFile = File(...)):
    file.file.seek(0)
    content_type, _ = mimetypes.guess_type(file.filename)
    if not content_type:
        content_type = "application/octet-stream"
    s3_url = upload_file_to_s3(file.file, file.filename, "product", content_type)
    return JSONResponse(content={"status": "ok", "filename": file.filename, "url": s3_url})
