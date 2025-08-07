from pydantic import BaseModel

class SignalRequest(BaseModel):
    signal: int
