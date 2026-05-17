from fastapi import FastAPI
import csv
import json
import os
import re
from datetime import datetime


app = FastAPI(title="Data Analysis API")

MOCKDATA_DIR = os.path.join(os.path.dirname(__file__), "mockdata")

def parse_warehouse_inventory():
    file_path = os.path.join(MOCKDATA_DIR, "warehouse_inventory.csv")
    signals = []
    if not os.path.exists(file_path):
        return signals
    with open(file_path, 'r', encoding='utf-8') as f:
        reader = csv.DictReader(f)
        for row in reader:
            signals.append({
                "source": "warehouse_inventory.csv",
                "event_type": "inventory_update",
                "product_id": row.get("product_id"),
                "stock_level": int(row.get("stock_level", 0)) if row.get("stock_level") else 0,
                "daily_sales_velocity": int(row.get("daily_sales_velocity", 0)) if row.get("daily_sales_velocity") else 0,
                "timestamp": row.get("timestamp")
            })
    return signals

def parse_sales_dashboard():
    file_path = os.path.join(MOCKDATA_DIR, "sales_dashboard.json")
    signals = []
    if not os.path.exists(file_path):
        return signals
    with open(file_path, 'r', encoding='utf-8') as f:
        try:
            data = json.load(f)
            # Parse events
            for event in data.get("events", []):
                signals.append({
                    "source": "sales_dashboard.json",
                    "event_type": event.get("event_type", "sales_event"),
                    "affected_products": event.get("affected_products", []),
                    "severity": event.get("severity", "unknown"),
                    "timestamp": event.get("timestamp", data.get("timestamp"))
                })
            # Parse stock data for comparison
            for stock in data.get("stock_data", []):
                signals.append({
                    "source": "sales_dashboard.json",
                    "event_type": "stock_update",
                    "product_id": stock.get("product_id"),
                    "stock_level": int(stock.get("stock_level", 0)),
                    "timestamp": stock.get("timestamp", data.get("timestamp"))
                })
        except json.JSONDecodeError:
            pass
    return signals

def parse_news_article():
    file_path = os.path.join(MOCKDATA_DIR, "news_article.txt")
    signals = []
    if not os.path.exists(file_path):
        return signals
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
        
    timestamp_match = re.search(r'Date:\s*(.+)', content)
    timestamp = timestamp_match.group(1).strip() if timestamp_match else "unknown"
    
    severity_match = re.search(r'severity.+?(\w+)', content, re.IGNORECASE)
    severity = severity_match.group(1).lower() if severity_match else "unknown"
    
    products = re.findall(r'(Widget_[A-Z])', content)
    
    signals.append({
        "source": "news_article.txt",
        "event_type": "news_update",
        "affected_products": products,
        "severity": severity,
        "content": content,
        "timestamp": timestamp
    })
    return signals

def parse_supplier_email():
    file_path = os.path.join(MOCKDATA_DIR, "supplier_email.txt")
    signals = []
    if not os.path.exists(file_path):
        return signals
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
        
    timestamp_match = re.search(r'Date:\s*(.+)', content) or re.search(r'Received:\s*(.+)', content)
    timestamp = timestamp_match.group(1).strip() if timestamp_match else "unknown"
    
    severity_match = re.search(r'Severity:\s*(\w+)', content, re.IGNORECASE)
    severity = severity_match.group(1).lower() if severity_match else "unknown"
    
    products = re.findall(r'(Widget_[A-Z])', content)
        
    signals.append({
        "source": "supplier_email.txt",
        "event_type": "supplier_communication",
        "affected_products": products,
        "severity": severity,
        "timestamp": timestamp
    })
    return signals

def parse_live_rate_feed():
    file_path = os.path.join(MOCKDATA_DIR, "live_rate_feed.json")
    signals = []
    if not os.path.exists(file_path):
        return signals
    with open(file_path, 'r', encoding='utf-8') as f:
        try:
            data = json.load(f)
            for rate in data.get("rates", []):
                signals.append({
                    "source": "live_rate_feed.json",
                    "event_type": rate.get("event_type", "rate_change"),
                    "affected_products": rate.get("affected_products", []),
                    "severity": rate.get("severity", "unknown"),
                    "rate": rate.get("rate"),
                    "timestamp": rate.get("timestamp", data.get("timestamp"))
                })
        except json.JSONDecodeError:
            pass
    return signals

def detect_contradictions(signals):
    resolutions = []
    
    inventory_by_sku = {}
    sales_by_sku = {}
    
    for sig in signals:
        if sig.get("event_type") == "inventory_update" and sig.get("product_id"):
            inventory_by_sku[sig["product_id"]] = sig
        elif sig.get("event_type") == "stock_update" and sig.get("product_id"):
            sales_by_sku[sig["product_id"]] = sig
            
    for sku, inv_sig in inventory_by_sku.items():
        if sku in sales_by_sku:
            sales_sig = sales_by_sku[sku]
            
            try:
                inv_time = datetime.fromisoformat(inv_sig["timestamp"].replace("Z", "+00:00"))
                sales_time = datetime.fromisoformat(sales_sig["timestamp"].replace("Z", "+00:00"))
            except Exception:
                continue
                
            inv_stock = inv_sig["stock_level"]
            sales_stock = sales_sig["stock_level"]
            
            if inv_stock == sales_stock:
                resolutions.append({
                    "product_id": sku,
                    "status": "match",
                    "trusted_source": "both",
                    "reason": "Stock levels match perfectly."
                })
                continue
                
            time_diff = sales_time - inv_time
            days_old = time_diff.total_seconds() / 86400.0
            
            stale_source = None
            if abs(days_old) > 1.0:
                stale_source = "warehouse_inventory.csv" if days_old > 0 else "sales_dashboard.json"
                trusted_source = "sales_dashboard.json" if days_old > 0 else "warehouse_inventory.csv"
            else:
                trusted_source = "sales_dashboard.json" if days_old > 0 else "warehouse_inventory.csv"
                
            older_stock = inv_stock if days_old > 0 else sales_stock
            newer_stock = sales_stock if days_old > 0 else inv_stock
            velocity = inv_sig.get("daily_sales_velocity", 0)
            
            expected_newer_stock = older_stock - (abs(days_old) * velocity)
            math_success = abs(expected_newer_stock - newer_stock) < 1.0
            
            if stale_source:
                reason_prefix = f"{stale_source} is stale (>24h older)."
            else:
                reason_prefix = f"Numbers conflict within 24h."
                
            if math_success:
                reason = f"{reason_prefix} Math verification succeeds (older - days*velocity = newer). Trusting newer source ({trusted_source})."
            else:
                reason = f"{reason_prefix} Math verification failed (Expected: {expected_newer_stock:.2f}, Actual: {newer_stock}). Trusting newer source ({trusted_source})."
                
            resolutions.append({
                "product_id": sku,
                "status": "conflict_resolved",
                "trusted_source": trusted_source,
                "reason": reason
            })
                
    return resolutions

def impact_analysis(signals):
    skus_path = os.path.join(MOCKDATA_DIR, "skus.json")
    suppliers_path = os.path.join(MOCKDATA_DIR, "suppliers.json")
    
    skus = []
    if os.path.exists(skus_path):
        with open(skus_path, 'r', encoding='utf-8') as f:
            skus = json.load(f)
            
    port_delay_active = False
    for sig in signals:
        if sig["source"] == "news_article.txt":
            content = sig.get("content", "").lower()
            if "port delay" in content:
                port_delay_active = True
                break

    new_pkr_rate = None
    for sig in signals:
        if sig["source"] == "live_rate_feed.json" and sig.get("rate"):
            new_pkr_rate = sig["rate"]
            
    risk_table = []
    
    for sku in skus:
        risk_events = []
        severity_score = 0
        
        if port_delay_active and sku.get("origin_country") == "China" and sku.get("status") == "active_transit":
            risk_events.append("Port delay affecting China transit")
            severity_score += 10 # High severity
            
        if new_pkr_rate and sku.get("origin_country") != "Pakistan": # recalculate import SKUs
            old_cost = sku.get("unit_cost_pkr", 0)
            base_usd = sku.get("base_cost_usd", 0)
            new_cost = base_usd * new_pkr_rate
            if new_cost != old_cost:
                risk_events.append(f"PKR rate change (Cost recalculated from {old_cost} to {new_cost})")
                severity_score += 5 # Medium severity
                sku["unit_cost_pkr"] = new_cost
                
        if risk_events:
            risk_table.append({
                "product_id": sku["product_id"],
                "origin_country": sku["origin_country"],
                "supplier_id": sku["supplier_id"],
                "risk_events": risk_events,
                "severity_score": severity_score,
                "new_unit_cost_pkr": sku.get("unit_cost_pkr")
            })
            
    # Sort by severity descending
    risk_table.sort(key=lambda x: x["severity_score"], reverse=True)
    return risk_table

import math

def make_decisions(risk_table, budget_cap):
    suppliers_path = os.path.join(MOCKDATA_DIR, "suppliers.json")
    suppliers = []
    if os.path.exists(suppliers_path):
        with open(suppliers_path, 'r', encoding='utf-8') as f:
            suppliers = json.load(f)
            
    decisions = []
    remaining_budget = budget_cap
    
    for item in risk_table:
        if item["severity_score"] > 0: # critical SKU
            sku = item["product_id"]
            cost_pkr = item["new_unit_cost_pkr"]
            
            # calculate order quantity needed (defaulting to 1000 for demonstration)
            desired_qty = 1000
            
            # find best available supplier
            best_supplier = None
            best_lead_time = float('inf')
            
            for sup in suppliers:
                if sup.get("status") == "available" and sku in sup.get("product_ids", []):
                    if sup.get("lead_days", 999) < best_lead_time:
                        best_supplier = sup
                        best_lead_time = sup.get("lead_days", 999)
                        
            if not best_supplier:
                decisions.append({
                    "product_id": sku,
                    "action_chain": ["notify_procurement"],
                    "reasons": [f"No available supplier found for {sku}."]
                })
                continue
                
            # calculate total order cost
            total_cost = desired_qty * cost_pkr
            
            # reduce order quantity to fit budget if needed
            reduced = False
            if total_cost > remaining_budget:
                reduced_qty = math.floor(remaining_budget / cost_pkr) if cost_pkr > 0 else 0
                desired_qty = reduced_qty
                total_cost = desired_qty * cost_pkr
                reduced = True
                
            if desired_qty > 0:
                remaining_budget -= total_cost
                
                chain = ["validate_stock", "notify_procurement", "place_order", "notify_buyers", "schedule_monitoring"]
                reasons = [
                    f"Validate current stock for {sku} before ordering.",
                    f"Notify procurement to prepare PO for {best_supplier['name']}.",
                    f"Place order for {desired_qty} units at {total_cost:,.2f} PKR (Lead time: {best_supplier['lead_days']} days)." + (" (Quantity reduced to fit budget)" if reduced else ""),
                    f"Notify buyers of incoming stock and new cost.",
                    f"Schedule monitoring for shipment from {best_supplier['country']}."
                ]
                
                decisions.append({
                    "product_id": sku,
                    "supplier_selected": best_supplier["supplier_id"],
                    "order_quantity": desired_qty,
                    "total_cost_pkr": total_cost,
                    "action_chain": chain,
                    "reasons": reasons
                })
            else:
                decisions.append({
                    "product_id": sku,
                    "action_chain": ["notify_procurement"],
                    "reasons": [f"Insufficient budget to order {sku}."]
                })
                
    return decisions

import random

def execute_actions(decisions):
    suppliers_path = os.path.join(MOCKDATA_DIR, "suppliers.json")
    buyers_path = os.path.join(MOCKDATA_DIR, "buyers.json")
    
    suppliers = []
    if os.path.exists(suppliers_path):
        with open(suppliers_path, 'r', encoding='utf-8') as f:
            suppliers = json.load(f)
            
    buyers = []
    if os.path.exists(buyers_path):
        with open(buyers_path, 'r', encoding='utf-8') as f:
            buyers = json.load(f)
            
    supplier_map = {s["supplier_id"]: s for s in suppliers}
    
    execution_logs = []
    
    for decision in decisions:
        sku = decision["product_id"]
        
        sku_log = {
            "product_id": sku,
            "actions": []
        }
        
        for action in decision.get("action_chain", []):
            action_record = {
                "action": action,
                "status": "success",
                "logs": []
            }
            
            if action == "place_order":
                supplier_id = decision.get("supplier_selected")
                supplier = supplier_map.get(supplier_id)
                api_endpoint = supplier.get("api_endpoint") if supplier else "unknown_endpoint"
                
                retries = 0
                success = False
                while retries < 3 and not success:
                    timestamp = datetime.utcnow().isoformat() + "Z"
                    # Simulate HTTP POST
                    if random.random() < 0.30: # 30% failure rate
                        action_record["logs"].append(f"[{timestamp}] POST {api_endpoint} - TIMEOUT/ERROR (Attempt {retries + 1}/3)")
                        retries += 1
                    else:
                        action_record["logs"].append(f"[{timestamp}] POST {api_endpoint} - SUCCESS (Attempt {retries + 1}/3)")
                        success = True
                
                if not success:
                    action_record["status"] = "failed"
                    action_record["logs"].append(f"[{datetime.utcnow().isoformat() + 'Z'}] Failed to place order after 3 attempts.")
            
            elif action == "notify_buyers":
                notified = False
                for buyer in buyers:
                    if sku in buyer.get("active_order_skus", []):
                        timestamp = datetime.utcnow().isoformat() + "Z"
                        email_text = f"Dear {buyer['name']},\n\nWe are writing to inform you of a supply chain event affecting your active order for {sku}. We have successfully procured replacement stock and will keep you updated on the delivery schedule.\n\nRegards,\nProcurement Team"
                        action_record["logs"].append(f"[{timestamp}] Sent email to {buyer['email']}. Content: {email_text}")
                        notified = True
                if not notified:
                    action_record["logs"].append(f"[{datetime.utcnow().isoformat() + 'Z'}] No buyers to notify for {sku}.")
            
            else:
                timestamp = datetime.utcnow().isoformat() + "Z"
                action_record["logs"].append(f"[{timestamp}] Executed internal action: {action} for {sku}.")
                
            sku_log["actions"].append(action_record)
            
        execution_logs.append(sku_log)
        
    return execution_logs

import time

def read_sources():
    all_signals = []
    all_signals.extend(parse_warehouse_inventory())
    all_signals.extend(parse_sales_dashboard())
    all_signals.extend(parse_news_article())
    all_signals.extend(parse_supplier_email())
    all_signals.extend(parse_live_rate_feed())
    return all_signals

@app.post("/analyze")
def analyze_data_post():
    start_time = time.time()
    
    # 1. read_sources
    signals = read_sources()
    sources_read = list(set([s.get("source") for s in signals if s.get("source")]))
    
    # Calculate before_state
    before_inventory = {}
    for s in signals:
        if s.get("event_type") == "inventory_update" and s.get("product_id"):
            before_inventory[s["product_id"]] = s["stock_level"]
            
    budget_cap = 8000000
    before_state = {
        "budget_pkr": budget_cap,
        "inventory": before_inventory.copy()
    }
    
    # 2. detect_contradiction
    resolutions = detect_contradictions(signals)
    conflict_detected = len(resolutions) > 0
    conflict_resolved = resolutions
    
    # 3. analyze_impact
    risk_table = impact_analysis(signals)
    
    # 4. make_decision
    decisions = make_decisions(risk_table, budget_cap)
    
    # Construct action_chain summary
    action_chain = []
    for d in decisions:
        for action in d.get("action_chain", []):
            action_chain.append(f"{d['product_id']}: {action}")
            
    # Calculate after_state based on decisions
    after_inventory = before_inventory.copy()
    remaining_budget = budget_cap
    for d in decisions:
        sku = d.get("product_id")
        qty = d.get("order_quantity", 0)
        cost = d.get("total_cost_pkr", 0)
        if sku in after_inventory:
            after_inventory[sku] += qty
        else:
            after_inventory[sku] = qty
        remaining_budget -= cost
            
    after_state = {
        "budget_pkr": remaining_budget,
        "inventory": after_inventory
    }
    
    # 5. execute_actions
    execution_log = execute_actions(decisions)
    
    end_time = time.time()
    total_latency_seconds = round(end_time - start_time, 4)
    
    return {
        "sources_read": sources_read,
        "conflict_detected": conflict_detected,
        "conflict_resolved": conflict_resolved,
        "risk_table": risk_table,
        "action_chain": action_chain,
        "execution_log": execution_log,
        "before_state": before_state,
        "after_state": after_state,
        "total_latency_seconds": total_latency_seconds
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
