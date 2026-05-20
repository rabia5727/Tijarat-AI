from fastapi import APIRouter, HTTPException
from models.user import UserProfile, UserPreferences, ProfileUpdateRequest, ApiResponse
from storage.user_store import UserStore

router = APIRouter(prefix="/api/user", tags=["User Profile"])

@router.post("/profile")
async def save_user_profile(profile: UserProfile):
    """Save or update user profile"""
    try:
        saved_profile = UserStore.save_profile(profile.phone, profile.dict())
        print(f"[OK] Profile saved for: {profile.name} ({profile.phone})")
        return ApiResponse(
            success=True,
            message="Profile saved successfully",
            data=saved_profile
        )
    except Exception as e:
        print(f"[ERROR] Error saving profile: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/profile/{phone}")
async def get_user_profile(phone: str):
    """Get user profile by phone number"""
    profile = UserStore.get_profile(phone)
    if profile:
        return ApiResponse(
            success=True,
            message="Profile retrieved successfully",
            data=profile
        )
    return ApiResponse(
        success=False,
        message="Profile not found",
        data=None
    )

@router.put("/profile/{phone}")
async def update_user_profile(phone: str, update_data: ProfileUpdateRequest):
    """Update existing user profile"""
    existing_profile = UserStore.get_profile(phone)
    if not existing_profile:
        raise HTTPException(status_code=404, detail="Profile not found")
    
    updated_profile = UserStore.update_profile(phone, update_data.dict())
    return ApiResponse(
        success=True,
        message="Profile updated successfully",
        data=updated_profile
    )

@router.post("/preferences")
async def save_user_preferences(prefs: UserPreferences):
    """Save user preferences (notifications, language)"""
    saved_prefs = UserStore.save_preferences(prefs.phone, prefs.dict())
    print(f"[OK] Preferences saved for: {prefs.phone}")
    return ApiResponse(
        success=True,
        message="Preferences saved successfully",
        data=saved_prefs
    )

@router.get("/preferences/{phone}")
async def get_user_preferences(phone: str):
    """Get user preferences by phone number"""
    preferences = UserStore.get_preferences(phone)
    return ApiResponse(
        success=True,
        message="Preferences retrieved successfully",
        data=preferences
    )

@router.delete("/profile/{phone}")
async def delete_user_profile(phone: str):
    """Delete user profile (for logout)"""
    UserStore.delete_profile(phone)
    return ApiResponse(
        success=True,
        message="Profile deleted successfully",
        data=None
    )