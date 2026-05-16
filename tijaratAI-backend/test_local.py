from main import analyze_data_post
import json

try:
    result = analyze_data_post()
    print("SUCCESS:")
    print(json.dumps(result, indent=2))
except Exception as e:
    import traceback
    print("ERROR:")
    traceback.print_exc()
