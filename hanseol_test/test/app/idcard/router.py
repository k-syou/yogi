from fastapi import APIRouter, UploadFile, File, Form, Depends
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session
from mtcnn import MTCNN
from app.idcard.model import IDCard
from app.upload.router import upload_file_to_s3
from datetime import datetime
from app.database.session import getDb
import os, uuid, requests, json, re, cv2

router = APIRouter()

clovaOcrUrl = "https://498atqm1gp.apigw.ntruss.com/custom/v1/44483/db1e416db1a7e190b01566afe117459cab949be0f6a1ac4ce7320e62a7c9e26c/general"
clovaSecret = "WHZ5cW5ucVRCSU9WTndsTll1SEhTVUhYVklzZ3J6eXI="

def parse_idcard_type(texts):
    types = ["주민등록증", "운전면허증", "여권", "외국인등록증"]
    for t in types:
        for s in texts:
            if t in s:
                return t
    return "기타"

def parseClovaOcr(ocrJson):
    fields = ocrJson['images'][0]['fields']
    texts = [f['inferText'] for f in fields]
    name = None
    for i, t in enumerate(texts):
        if re.fullmatch(r"[가-힣]{2,5}", t):
            if i+1 < len(texts) and re.match(r"\d{6}-\d{7}", texts[i+1]):
                name = t
                break
    idNumber = next((t for t in texts if re.match(r"\d{6}-\d{7}", t)), None)
    addrStart = addrEnd = None
    for i, t in enumerate(texts):
        if t.startswith("경기도") or t.startswith("서울특별시") or t.startswith("부산광역시"):
            addrStart = i
        if addrStart is not None and (t.endswith("호") or t.endswith("단지)") or t.endswith("동)")):
            addrEnd = i
            break
    address = " ".join(texts[addrStart:addrEnd+1]) if addrStart is not None and addrEnd is not None else None
    idcard_type = parse_idcard_type(texts)
    return name, idNumber, address, idcard_type

def cropFaceMtcnn(imagePath, outPath):
    img = cv2.imread(imagePath)
    detector = MTCNN()
    result = detector.detect_faces(img)
    if not result:
        print("There are no faces")
        return None
    x, y, w, h = result[0]['box']
    x, y = max(x, 0), max(y, 0)
    faceImg = img[y:y+h, x:x+w]
    cv2.imwrite(outPath, faceImg)
    print("Crop 완료:", outPath)
    return outPath

@router.post("/register-idcard")
async def register_idcard(user_id: str = Form(...), idcard: UploadFile = File(...), db: Session = Depends(getDb)):
    # 1. 저장
    #idcard_path = os.path.join(uploadFolder, f"{user_id}_idcard.jpg")
    #with open(idcard_path, "wb") as f:
    #    f.write(await idcard.read())
    
    tmp_idcard_path = f"/tmp/{user_id}_idcard.jpg"
    with open(tmp_idcard_path, "wb") as f:
        f.write(await idcard.read())
    
    # 2. OCR
    message = {
        "version": "V2",
        "requestId": user_id,
        "timestamp": 0,
        "images": [{"format": "jpg", "name": "demo"}]
    }
    headers = {"X-OCR-SECRET": clovaSecret}
    files = {'file': open(tmp_idcard_path, 'rb')}
    data = {'message': json.dumps(message)}
    response = requests.post(clovaOcrUrl, headers=headers, files=files, data=data)
    if response.status_code != 200:
        return JSONResponse(content={"error": "OCR failed", "msg": response.text}, status_code=500)
    ocrJson = response.json()
    name, idNumber, address, idcard_type = parseClovaOcr(ocrJson)

    # 3. 얼굴 crop (신분증)
    #idface_path = os.path.join(faceFolder, f"{user_id}_idface.jpg")
    #idface_crop = cropFaceMtcnn(idcard_path, idface_path)
    tmp_idface_path = f"/tmp/{user_id}_idface.jpg"
    idface_crop = cropFaceMtcnn(tmp_idcard_path, tmp_idface_path)
    
    with open(tmp_idcard_path, "rb") as f:
        idcard_s3_url = upload_file_to_s3(f, f"{user_id}_idcard.jpg", folder="idcard", content_type="image/jpeg")
    with open(tmp_idface_path, "rb") as f:
        idface_s3_url = upload_file_to_s3(f, f"{user_id}_idface.jpg", folder="face", content_type="image/jpeg")
    
    os.remove(tmp_idcard_path)
    os.remove(tmp_idface_path)

    #DB 저장
    new_idcard = IDCard(
        user_id=user_id,
        s3_url=idcard_s3_url,
        idcard_type=idcard_type,
        owner_name=name,
        registered_at=datetime.utcnow(),
        extra_info={} 
    )
    db.add(new_idcard)
    db.commit()
    db.refresh(new_idcard)

    return JSONResponse(content={
        "msg": "신분증 등록/OCR/얼굴추출 완료",
        "idcard_s3_url": idcard_s3_url,
        "idface_s3_url": idface_s3_url,
        "name": name, "idNumber": idNumber, "address": address
    })

