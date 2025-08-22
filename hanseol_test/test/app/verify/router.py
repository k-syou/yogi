from fastapi import APIRouter, File, UploadFile, Form
from fastapi.responses import JSONResponse
import os
from deepface import DeepFace
import boto3

from app.websocket.router import connected_clients
from app.upload.router import upload_file_to_s3
import json

router = APIRouter()

def download_s3_to_tmp(s3_url_or_key, tmp_path):
    # s3_url_or_key가 url이라면 파싱해서 key로 변환
    import re
    m = re.search(r"amazonaws.com/(.+)", s3_url_or_key)
    if m:
        key = m.group(1)
    else:
        key = s3_url_or_key

    AWS_REGION = os.getenv("AWS_DEFAULT_REGION", "ap-northeast-2")
    AWS_BUCKET = os.getenv("AWS_S3_BUCKET")
    AWS_ACCESS_KEY = os.getenv("AWS_ACCESS_KEY_ID")
    AWS_SECRET_KEY = os.getenv("AWS_SECRET_ACCESS_KEY")

    s3 = boto3.client(
        "s3",
        region_name=AWS_REGION,
        aws_access_key_id=AWS_ACCESS_KEY,
        aws_secret_access_key=AWS_SECRET_KEY
    )

    s3.download_file(AWS_BUCKET, key, tmp_path)
    return tmp_path

@router.post("/verify-face")
async def verify_face(user_id: str = Form(...), client_id: str = Form(...), selfie: UploadFile = File(...)):
    # 1. 셀카 임시 저장 & S3 업로드
    tmp_selfie_path = f"/tmp/{user_id}_selfie.jpg"
    with open(tmp_selfie_path, "wb") as f:
        f.write(await selfie.read())
    with open(tmp_selfie_path, "rb") as f:
        selfie_s3_url = upload_file_to_s3(f, f"{user_id}_selfie.jpg", folder="selfie", content_type="image/jpeg")

    # 2. DB에서 신분증 얼굴(S3 url/key) 가져오기
    # 여기선 예시로 직접 url 사용
    idface_s3_url = f"https://{os.getenv('AWS_S3_BUCKET')}.s3.{os.getenv('AWS_DEFAULT_REGION')}.amazonaws.com/face/{user_id}_idface.jpg"

    # 3. S3에서 신분증 얼굴 임시 다운로드
    tmp_idface_path = f"/tmp/{user_id}_idface.jpg"
    download_s3_to_tmp(idface_s3_url, tmp_idface_path)

    # 4. DeepFace 비교
    try:
        result = DeepFace.verify(
            tmp_idface_path, tmp_selfie_path,
            model_name="Facenet",
            detector_backend="opencv"
        )
        verified = result.get("verified", False)
        distance = result.get("distance")
        error = None
    except Exception as e:
        verified = False
        distance = None
        error = str(e)
    
    # 5. 인증 정보 웹소켓 통신
    if verified:
        ws = connected_clients.get(client_id)
        if ws:
            await ws.send_text(json.dumps({
                "cmd": "open_door",
                "result": 1,
                "msg": "얼굴 인증 성공"
            }))
            print(f"[서버] {client_id} 하드웨어에 문 열림 명령 전송")
        else:
            print(f"[서버] {client_id}에 대한 웹소켓 연결 없음(문 안열림)")
            
            
    # 6. 임시 파일 삭제
    os.remove(tmp_selfie_path)
    os.remove(tmp_idface_path)

    # 7. 결과 반환
    return JSONResponse(content={
        "verified": verified,
        "distance": distance,
        "error": error
    })




