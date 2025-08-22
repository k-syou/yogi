from fastapi import APIRouter, UploadFile, File
from fastapi.responses import JSONResponse
import os, uuid, requests, json, re, cv2
from deepface import DeepFace
from mtcnn import MTCNN

router = APIRouter()

uploadFolder = './static/uploads'
faceFolder = './static/faces'
os.makedirs(uploadFolder, exist_ok=True)
os.makedirs(faceFolder, exist_ok=True)

clovaOcrUrl = "https://498atqm1gp.apigw.ntruss.com/custom/v1/44483/db1e416db1a7e190b01566afe117459cab949be0f6a1ac4ce7320e62a7c9e26c/general"
clovaSecret = "WHZ5cW5ucVRCSU9WTndsTll1SEhTVUhYVklzZ3J6eXI="

def parseClovaOcr(ocrJson):
    fields = ocrJson['images'][0]['fields']
    texts = [f['inferText'] for f in fields]
    name = None
    for i, t in enumerate(texts):
        if re.fullmatch(r"[°¡-ÆR]{2,5}", t):
            if i+1 < len(texts) and re.match(r"\d{6}-\d{7}", texts[i+1]):
                name = t
                break
    idNumber = next((t for t in texts if re.match(r"\d{6}-\d{7}", t)), None)
    addrStart = addrEnd = None
    for i, t in enumerate(texts):
        if t.startswith("°æ±âµµ") or t.startswith("¼­¿ïÆ¯º°½Ã") or t.startswith("ºÎ»ê±¤¿ª½Ã"):
            addrStart = i
        if addrStart is not None and (t.endswith("È£") or t.endswith("´ÜÁö)") or t.endswith("µ¿)")):
            addrEnd = i
            break
    address = " ".join(texts[addrStart:addrEnd+1]) if addrStart is not None and addrEnd is not None else None
    return name, idNumber, address

def maskIdNumber(idNumber):
    if idNumber and '-' in idNumber:
        return idNumber[:8] + '*******'
    return idNumber

def maskAddress(address):
    if address:
        tokens = address.split()
        if len(tokens) > 3:
            return " ".join(tokens[:3]) + " **"
        else:
            return address
    return address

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
    print("Crop ¿Ï·á:", outPath)
    return outPath

@router.post("/verify-id")
async def verifyId(idcard: UploadFile = File(...), selfie: UploadFile = File(...)):
    uid = str(uuid.uuid4())
    idcardPath = os.path.join(uploadFolder, f"id_{uid}.jpg")
    selfiePath = os.path.join(uploadFolder, f"selfie_{uid}.jpg")

    with open(idcardPath, "wb") as f:
        f.write(await idcard.read())
    with open(selfiePath, "wb") as f:
        f.write(await selfie.read())

    # CLOVA OCR ¿äÃ»
    message = {
        "version": "V2",
        "requestId": uid,
        "timestamp": 0,
        "images": [{"format": "jpg", "name": "demo"}]
    }
    headers = {"X-OCR-SECRET": clovaSecret}
    files = {'file': open(idcardPath, 'rb')}
    data = {'message': json.dumps(message)}
    response = requests.post(clovaOcrUrl, headers=headers, files=files, data=data)
    if response.status_code != 200:
        return JSONResponse(content={"error": "OCR failed", "msg": response.text}, status_code=500)
    ocrJson = response.json()

    # OCR °á°ú ÆÄ½Ì/ºñ½Äº°È­
    name, idNumber, address = parseClovaOcr(ocrJson)
    maskedId = maskIdNumber(idNumber)
    maskedAddr = maskAddress(address)

    # ¾ó±¼ crop (OpenCV)
    idFacePath = os.path.join(faceFolder, f"idface_{uid}.jpg")
    idFaceCrop = cropFaceMtcnn(idcardPath, idFacePath)

    # DeepFace ¾ó±¼ ºñ±³
    if idFaceCrop:
        try:
            result = DeepFace.verify(
                idFaceCrop, selfiePath,
                model_name="Facenet",
                detector_backend="opencv"
            )
            verified = result.get("verified", False)
            distance = result.get("distance")
            deepfaceError = None
        except Exception as e:
            verified = False
            distance = None
            deepfaceError = str(e)
    else:
        verified = False
        distance = None
        deepfaceError = "There are no faces"

    res = {
        "name": name,
        "idNumber": maskedId,
        "address": maskedAddr,
        "faceSimilarity": distance,
        "verified": verified,
        "error": deepfaceError
    }
    return JSONResponse(content=res)