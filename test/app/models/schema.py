from pydantic import BaseModel
from typing import Optional

class FaceOpenRequest(BaseModel):
    device_id: str
    user_name: Optional[str] = "testuser"  # per spec: default to testuser
    # If hardware will not send filename back, we can optionally hint a prefix
    # NOTE: your project uses the folder "face/" (not "faces/")
    s3_prefix: Optional[str] = "face/"

class FaceOpenResponse(BaseModel):
    ok: bool
    step: str
    captured_filename: Optional[str] = None
    captured_url: Optional[str] = None
    reason: Optional[str] = None
