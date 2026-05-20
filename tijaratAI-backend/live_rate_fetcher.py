# live_rate_fetcher.py
import requests
import json
import os
from datetime import datetime

MOCKDATA_DIR = os.path.join(os.path.dirname(__file__), "mockdata")

def fetch_live_pkr_rate():
    """Fetch live PKR/USD rate and return it"""
    try:
        # Free API - no API key required
        url = "https://api.exchangerate-api.com/v4/latest/USD"
        response = requests.get(url, timeout=5)
        
        if response.status_code == 200:
            data = response.json()
            pkr_rate = data.get('rates', {}).get('PKR')
            
            if pkr_rate:
                print(f"[OK] Live PKR Rate: {pkr_rate}")
                return pkr_rate
    except Exception as e:
        print(f"[Warning] Could not fetch live rate: {e}")
    
    # Fallback to your static rate from news article
    return 307.8
 
def update_live_rate_file():
    """Update the live_rate_feed.json file with current rate"""
    rate = fetch_live_pkr_rate()
    
    # Create the exact format your parse_live_rate_feed() expects
    live_data = {
        "timestamp": datetime.now().isoformat(),
        "rates": [
            {
                "currency_pair": "USD/PKR",
                "rate": rate,
                "event_type": "rate_change",
                "affected_products": ["Widget_A", "Widget_C"],
                "severity": "high",
                "timestamp": datetime.now().isoformat()
            }
        ]
    }
    
    # Write to mockdata file
    file_path = os.path.join(MOCKDATA_DIR, "live_rate_feed.json")
    with open(file_path, 'w') as f:
        json.dump(live_data, f, indent=2)
    
    print(f"[Info] Updated live_rate_feed.json with PKR: {rate}")
    return rate

# Run this when the script is called directly
if __name__ == "__main__":
    update_live_rate_file()