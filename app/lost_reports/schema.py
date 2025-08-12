# app/item/schema.py

from pydantic import BaseModel, Field, ConfigDict, field_validator
from datetime import date
from typing import Optional, List


# 내 분실물 등록
class UserItemCreate(BaseModel):
    description: Optional[str] = None
    categoryId: int  # leaf만 받기
    colorId: Optional[List[int]] = None
    lostItemImg: Optional[str] = None

class CategoryNode(BaseModel):
    id: int
    title: str
    children: List["CategoryNode"] = Field(default_factory=list)
    model_config = ConfigDict(from_attributes=True)

CategoryNode.update_forward_refs()

# 분실물 등록 응답
class UserItemResponse(BaseModel):
    id: int
    description: Optional[str]
    colorId: Optional[List[int]]
    lostItemImg: Optional[str]
    categoryTree: Optional[CategoryNode] = None
    status: str
    createdAt: date   # <- date 유지
    userId: int
    username: Optional[str] = None
    model_config = ConfigDict(from_attributes=True)

    # datetime -> date 변환
    @field_validator("createdAt", mode="before")
    @classmethod
    def _to_date(cls, v):
        if isinstance(v, date):
            return v.date()
        return v


# 내 분실물 수정
# 'UserItemUpdate'는 사용자가 자신의 분실물을 수정할 때 사용하는 스키마`
class UserItemUpdate(BaseModel):
  description: Optional[str] = None
  categoryId: Optional[int] = None
  colorId: Optional[List[int]] = None
  lostItemImg: Optional[str] = None

# 내 분실물 수정
class UpdateItemResponse(BaseModel):
    description: Optional[str] = None
    colorId: Optional[List[int]] = None
    lostItemImg: Optional[str] = None
    categoryTree: Optional[CategoryNode] = None
    status: str
    createdAt: date   # <- date 유지
    userId: int
    username: str
    model_config = ConfigDict(from_attributes=True)

    # datetime -> date 변환
    @field_validator("createdAt", mode="before")
    @classmethod
    def _to_date(cls, v):
        if isinstance(v, date):
            return v.date()
        return v
    

# 분실물 삭제 응답
class DeleteItemResponse(BaseModel):
    id: int

    class Config:
      from_attributes = True


# 메시지와 함께 분실물 등록 응답      
class CreateItemResponse(BaseModel):
    message: str
    item: UserItemResponse  # 기존 정의된 스키마 재사용

    class Config:
        from_attributes = True
        

        
# 분실물 수령 요청 응답
class ClaimRequestResponse(BaseModel):
    id: int
    status: str

    model_config = {
        "from_attributes": True
    }
    
# 분실물 수령 취소 응답
class CancelClaimResponse(BaseModel):
    id: int
    status: str

    model_config = { "from_attributes": True }

# 분실물 수령 완료 응답
class CompleteClaimResponse(BaseModel):
    id: int
    status: str

    model_config = { "from_attributes": True }