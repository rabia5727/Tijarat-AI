from fastapi import APIRouter, HTTPException
from datetime import datetime
import os
import json

router = APIRouter(prefix="/api/data-sources", tags=["Data Sources"])

# Get the mockdata directory path
MOCKDATA_DIR = os.path.join(os.path.dirname(os.path.dirname(__file__)), "mockdata")

@router.get("")
async def get_data_sources():
    """Returns the status of all 5 data sources from mockdata folder"""
    
    sources_config = [
        {
            "id": "warehouse_inventory",
            "title": "Warehouse inventory",
            "subtitle": "Live stock tracking",
            "filename": "warehouse_inventory.csv",
            "icon": "inventory",
            "file_type": "CSV"
        },
        {
            "id": "sales_dashboard",
            "title": "Sales dashboard",
            "subtitle": "POS & E-commerce",
            "filename": "sales_dashboard.json",
            "icon": "dashboard",
            "file_type": "JSON"
        },
        {
            "id": "market_news",
            "title": "Market news",
            "subtitle": "Global trade updates",
            "filename": "news_article.txt",
            "icon": "newspaper",
            "file_type": "TXT"
        },
        {
            "id": "supplier_emails",
            "title": "Supplier emails",
            "subtitle": "Communication logs",
            "filename": "supplier_email.txt",
            "icon": "email",
            "file_type": "TXT"
        },
        {
            "id": "pkr_usd_rate",
            "title": "PKR/USD rate",
            "subtitle": "Real-time forex feed",
            "filename": "live_rate_feed.json",
            "icon": "currency",
            "file_type": "JSON"
        }
    ]
    
    sources = []
    for source_config in sources_config:
        file_path = os.path.join(MOCKDATA_DIR, source_config["filename"])
        
        if os.path.exists(file_path):
            stat = os.stat(file_path)
            size_kb = round(stat.st_size / 1024, 2)
            last_modified = datetime.fromtimestamp(stat.st_mtime).isoformat()
            
            sources.append({
                "id": source_config["id"],
                "title": source_config["title"],
                "subtitle": source_config["subtitle"],
                "icon": source_config["icon"],
                "status": "ready",
                "details": {
                    "size_kb": size_kb,
                    "last_updated": last_modified,
                    "file_type": source_config["file_type"]
                }
            })
        else:
            sources.append({
                "id": source_config["id"],
                "title": source_config["title"],
                "subtitle": source_config["subtitle"],
                "icon": source_config["icon"],
                "status": "pending",
                "details": {
                    "size_kb": 0,
                    "last_updated": None,
                    "file_type": source_config["file_type"]
                }
            })
    
    return {
        "success": True,
        "sources": sources,
        "total_sources": len(sources),
        "ready_sources": len([s for s in sources if s["status"] == "ready"]),
        "timestamp": datetime.now().isoformat()
    }

@router.get("/{source_id}")
async def get_source_data(source_id: str):
    """Get the actual content of a specific data source"""
    
    source_map = {
        "warehouse_inventory": "warehouse_inventory.csv",
        "sales_dashboard": "sales_dashboard.json",
        "market_news": "news_article.txt",
        "supplier_emails": "supplier_email.txt",
        "pkr_usd_rate": "live_rate_feed.json",
    }
    
    if source_id not in source_map:
        raise HTTPException(status_code=404, detail="Source not found")
    
    file_path = os.path.join(MOCKDATA_DIR, source_map[source_id])
    
    if not os.path.exists(file_path):
        raise HTTPException(status_code=404, detail="Data source file not found")
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    parsed_content = None
    if source_map[source_id].endswith('.json'):
        try:
            parsed_content = json.loads(content)
        except:
            parsed_content = None
    
    return {
        "success": True,
        "source_id": source_id,
        "content": content,
        "parsed_content": parsed_content,
        "file_type": source_map[source_id].split(".")[-1].upper()
    }