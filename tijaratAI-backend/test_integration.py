import requests
import json

BASE_URL = "http://localhost:8000"

def test_tijarat_api():
    print("=== STARTING TIJARAT-AI API INTEGRATION TEST ===")
    
    # 1. Test Save Profile
    print("\n1. Testing POST /api/user/profile...")
    profile_data = {
        "phone": "03001234567",
        "name": "Rabia Noor",
        "city": "Lahore",
        "budget": "5000000",
        "categories": ["Electronics", "Raw Materials"],
        "origins": ["China", "UAE"],
        "email": "rabeeea.noor@gmail.com"
    }
    
    response = requests.post(f"{BASE_URL}/api/user/profile", json=profile_data)
    print(f"Status Code: {response.statusCode if hasattr(response, 'statusCode') else response.status_code}")
    profile_res = response.json()
    print("Response:")
    print(json.dumps(profile_res, indent=2))
    assert profile_res["success"] is True, "Profile save failed!"
    print("Save Profile [PASSED]")
    
    # 2. Test Get Profile
    print("\n2. Testing GET /api/user/profile/03001234567...")
    response = requests.get(f"{BASE_URL}/api/user/profile/03001234567")
    print(f"Status Code: {response.status_code}")
    get_res = response.json()
    print("Response:")
    print(json.dumps(get_res, indent=2))
    assert get_res["success"] is True, "Profile retrieval failed!"
    assert get_res["data"]["name"] == "Rabia Noor", "Profile name mismatch!"
    print("Get Profile [PASSED]")
    
    # 3. Test Data Sources
    print("\n3. Testing GET /api/data-sources...")
    response = requests.get(f"{BASE_URL}/api/data-sources")
    print(f"Status Code: {response.status_code}")
    sources_res = response.json()
    print(f"Ready Sources: {sources_res['ready_sources']}/{sources_res['total_sources']}")
    assert sources_res["success"] is True, "Data sources request failed!"
    print("Data Sources [PASSED]")
    
    # 4. Test Analyze
    print("\n4. Testing POST /analyze...")
    analyze_payload = {
        "user_phone": "03001234567",
        "execute_real": False
    }
    response = requests.post(f"{BASE_URL}/analyze", json=analyze_payload)
    print(f"Status Code: {response.status_code}")
    analyze_res = response.json()
    
    # Print critical summary from analyze response
    print("\nAnalysis Summary:")
    print(f"User Name: {analyze_res.get('user_name')}")
    print(f"User Budget: {analyze_res.get('user_budget')}")
    print(f"Conflict Detected: {analyze_res.get('conflict_detected')}")
    print(f"Total Risks Identified: {len(analyze_res.get('risk_table', []))}")
    print(f"Total Decisions Made: {len(analyze_res.get('decisions', []))}")
    print(f"Total Actions Executed: {len(analyze_res.get('execution_log', []))}")
    
    # Assert successful analysis
    assert analyze_res["success"] is True, "Analysis failed!"
    print("\nAnalyze Integration [PASSED]")
    print("\n=== ALL TIJARAT-AI API TESTS PASSED SUCCESSFULLY! ===")

if __name__ == "__main__":
    test_tijarat_api()
