from typing import Dict, Optional
from models.user import UserProfile, UserPreferences

# In-memory storage (replace with database in production)
user_profiles: Dict[str, dict] = {}
user_preferences: Dict[str, dict] = {}

class UserStore:
    @staticmethod
    def save_profile(phone: str, profile_data: dict) -> dict:
        """Save or update user profile"""
        user_profiles[phone] = profile_data
        return user_profiles[phone]
    
    @staticmethod
    def get_profile(phone: str) -> Optional[dict]:
        """Get user profile by phone number"""
        return user_profiles.get(phone)
    
    @staticmethod
    def update_profile(phone: str, profile_data: dict) -> Optional[dict]:
        """Update existing user profile"""
        if phone not in user_profiles:
            return None
        user_profiles[phone].update(profile_data)
        return user_profiles[phone]
    
    @staticmethod
    def save_preferences(phone: str, preferences_data: dict) -> dict:
        """Save user preferences"""
        user_preferences[phone] = preferences_data
        return user_preferences[phone]
    
    @staticmethod
    def get_preferences(phone: str) -> dict:
        """Get user preferences by phone number"""
        return user_preferences.get(phone, {
            "phone": phone,
            "notifications_enabled": True,
            "language": "English (US)",
            "language_code": "en_US"
        })
    
    @staticmethod
    def delete_profile(phone: str) -> bool:
        """Delete user profile (for logout)"""
        if phone in user_profiles:
            del user_profiles[phone]
        if phone in user_preferences:
            del user_preferences[phone]
        return True