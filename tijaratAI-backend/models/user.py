from pydantic import BaseModel
from typing import List, Optional

class UserProfile(BaseModel):
    phone: str
    name: str
    city: str
    budget: str
    categories: List[str]
    origins: List[str]
    email: str

class UserPreferences(BaseModel):
    phone: str
    notifications_enabled: bool = True
    language: str = "English (US)"
    language_code: str = "en_US"

class ProfileUpdateRequest(BaseModel):
    name: str
    city: str
    budget: str
    categories: List[str]
    origins: List[str]
    email: str

class ApiResponse(BaseModel):
    success: bool
    message: str
    data: Optional[dict] = None