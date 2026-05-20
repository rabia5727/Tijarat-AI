# 🪐 TijaratAI - Intelligent Import Advisor & Supply Chain Orchestrator

TijaratAI is an enterprise-grade, multi-agent import planning and supply chain optimization platform designed specifically for modern Pakistani importers and merchants. By automating the ingestion of multi-format logs, reconciling inventory conflicts, scoring cross-border geopolitical and macroeconomic risks, and executing optimized orders under strict budget boundaries, TijaratAI acts as a dynamic autopilot for international trade.

---

## 📖 Project Overview & Problem Statement

Importers and trading houses in Pakistan face a highly volatile, complex global environment. Key obstacles include:

1.  **Macroeconomic Shocks (Currency Volatility)**: Rapid fluctuations in the USD/PKR exchange rate quickly render existing cost margins obsolete. Merchants need real-time recalculations of replacement unit costs to avoid selling at a loss.
2.  **Geopolitical and Logistics Congestion**: Port delays (especially along the critical China-to-Karachi shipping lanes) create stockouts. Planning systems must dynamically identify alternative hubs (e.g., UAE/Dubai) to bypass shipping bottlenecks.
3.  **Data Contradictions (POS vs. Physical Stock)**: Modern trading hubs suffer from sync errors between electronic point-of-sale (POS) terminals and physical warehouses. Manual reconciliation is slow and prone to errors.
4.  **Complex Decision-Making Under Budget Limits**: Importers operate under strict capital budgets. Selecting which items to order, from which suppliers, and how much to cut back when capital is scarce requires real-time linear optimization.

**TijaratAI** addresses these challenges by orchestrating a dedicated team of autonomous agents that ingest data, resolve discrepancies, evaluate risks, optimize procurement schedules, and execute automated actions.

---

## 🏗️ System Architecture & Data Flow

TijaratAI is structured as a decoupled application featuring a high-performance Python backend (FastAPI) and a highly responsive, modern cross-platform frontend (Flutter).

```mermaid
graph TB
    subgraph "Flutter Native Frontend App"
        UI["UI Components (Material 3)"]
        Prov["Provider State Layer"]
        API_Cli["API Service Client"]
    end

    subgraph "FastAPI Microservice Backend"
        Router["API Endpoints (/analyze, /api/user/*)"]
        Store["In-Memory Cache (UserStore)"]
        Engine["Multi-Agent Decision Core"]
    end

    subgraph "APIs & Data Layers"
        Mock["Mock Data Files (CSV, JSON, TXT)"]
        Forex["open.er-api.com (Live exchange)"]
        subgraph "Google Cloud Integration Layer"
            Fire["Firestore (Persistent Profiles)"]
            PubSub["Pub/Sub (Ingestion Event Broker)"]
            Tasks["Cloud Tasks (Email Queue & Retries)"]
            Gmail["Gmail API (OAuth 2.0 Communications)"]
        end
    end

    %% Communications
    UI --> Prov
    Prov --> API_Cli
    API_Cli -- "REST HTTPS (Timeout: 15s)" --> Router

    Router --> Store
    Router --> Engine
    Engine --> Mock
    Engine --> Forex
    Engine --> Fire
    Engine --> PubSub
    Engine --> Tasks
    Engine --> Gmail
```

### Architecture Description
1.  **Frontend Application (Flutter)**: Uses the **Provider Pattern** for reactive state updates. It manages state for active analysis runs, user configuration tables, resolved contradictions, and live execution progress. It queries the backend via REST endpoints with a standard 15-second network timeout wrapper.
2.  **Backend Application (FastAPI)**: Serves as the analytical and business logic core. It processes user credentials, manages in-memory data caches, parses input documents, and triggers the multi-agent decision cycle.
3.  **Data & Google Cloud Production Topography**:
    *   **Firestore**: Conceptually stores persistent merchant accounts, preferences, active SKU inventories, and historic order logs.
    *   **Pub/Sub**: Handles async message integration between live warehouse registers, external logistics, and POS platforms to ensure reliable ingestion.
    *   **Cloud Tasks**: Queues analytical background operations and retries email deliveries.
    *   **Gmail API**: Integrates via OAuth 2.0 to send styled procurement invoices and customer delay notifications directly to mailboxes.
    *   **open.er-api.com**: Automatically fetches live USD/PKR forex exchange rates, providing the basis for accurate currency shock estimations.

---

## 🤖 The 5 Multi-Agent Systems Explained

The analytical pipeline of TijaratAI is driven by five distinct agents acting in a coordinated chain. Below is their logical breakdown, including inputs and outputs:

### 1. Content Reader Agent
*   **Role**: Ingests raw data from unstructured, semi-structured, and structured sources.
*   **Input**: 
    *   `warehouse_inventory.csv` (structured stock telemetry)
    *   `sales_dashboard.json` (structured POS events)
    *   `news_article.txt` (unstructured text report)
    *   `supplier_email.txt` (semi-structured email)
    *   `live_rate_feed.json` (forex JSON payload)
*   **Output**: A standardized dictionary of parsed signals containing raw numerical values, event types, severity metadata, and date arrays.

### 2. Contradiction Resolver Agent
*   **Role**: Resolves inventory tracking anomalies between Point-of-Sale logs and physical warehouse inventory.
*   **Input**: Standardized signals from the Content Reader Agent.
*   **Output**: Reconciled true stock counts per SKU, along with mathematical verification logs.
*   **Logic**: Performs deterministic calculations:
    $$\text{Expected Stock} = \text{Older Stock} - (\text{Days Delta} \times \text{Daily Velocity})$$
    If the expected stock level matches the actual newer stock level, it confirms and trusts the newer source. Otherwise, it logs a mismatch but adopts the newer transaction as the authoritative record.

### 3. Impact Analyzer Agent
*   **Role**: Evaluates supply chain, macroeconomic, and stockout hazards.
*   **Input**: Reconciled stock signals, parsed market news, active shipping logs, and live USD/PKR exchange rates.
*   **Output**: A ranked Risk Table where each SKU is assigned a severity score (0 to 25) based on risk factors.
*   **Risk Metrics**:
    *   *Port Delays*: Checked if the origin country (e.g., China) is marked as delayed in news logs.
    *   *Stockout Timelines*: Calculated as:
        $$\text{Stockout Hours} = \left(\frac{\text{Current Stock}}{\text{Daily Velocity}}\right) \times 24$$
    *   *Currency Cost Shock*: Evaluates cost changes based on live exchange rates:
        $$\text{New unit cost} = \text{Base Cost (USD)} \times \text{New exchange rate}$$

### 4. Decision Maker Agent
*   **Role**: Formulates replenishment orders, checks budget constraints, and selects alternative routes.
*   **Input**: Ranked Risk Table, active supplier catalog, and the merchant's budget cap.
*   **Output**: List of optimized purchase orders, budget allocations, and alternative supplier fallbacks.
*   **Logic**: Checks replenishment requests against remaining capital. If an order exceeds budget limits or faces port delays, the agent routes the procurement path to alternative suppliers (e.g. falling back from a China-based supplier to Dubai-based supplier SUP002) to stay within budget constraints and ensure timely delivery.

### 5. Outcome Reporter Agent
*   **Role**: Handles communications and telemetry logs.
*   **Input**: Approved purchase orders, shipping timetables, and merchant contact data.
*   **Output**: Live terminal execution logs, formatted procurement emails, and automated customer delay updates.
*   **Logic**: Formulates HTML templates and executes Gmail deliveries. If the order is delayed, it calculates a compensatory discount (e.g. 10%) and automatically emails the affected buyers.

---

## 🔌 API & Integration Specifications

TijaratAI utilizes a hybrid integration architecture combining live external services, Google Cloud utilities, and local file mocks:

```
                  ┌──────────────────────────────────────────────┐
                  │               TijaratAI Core                 │
                  └───────┬──────────────┬──────────────┬────────┘
                          │              │              │
    [ Live Forex REST API ]    [ Local Files / Mocks ]  │
    (open.er-api.com)           (CSV, JSON, TXT logs)   │
                                                        ▼
                                           [ Google Cloud Services ]
                                            ├── Firestore (Profile cache)
                                            ├── Pub/Sub (Event broker)
                                            ├── Cloud Tasks (Job queue)
                                            └── Gmail API (OAuth 2.0 mail)
```

1.  **Live Forex Feed (`open.er-api.com`)**:
    *   Queries `https://api.exchangerate-api.com/v4/latest/USD` dynamically to capture the latest exchange rate.
    *   Includes an automatic fallback to `307.8` PKR/USD if the external feed is offline or blocked.
2.  **Google Cloud Platform (GCP) Services**:
    *   **Firestore**: Manages the storage of user profiles, transaction logs, and metadata.
    *   **Pub/Sub**: Receives sales receipts and warehouse scan actions asynchronously, serving as a reliable broker.
    *   **Cloud Tasks**: Automates analytical schedules and manages backoff/retries for critical email notification pipelines.
    *   **Gmail API**: Utilizes secure OAuth 2.0 with the Google Client Discovery Library (`googleapiclient.discovery.build`) to send HTML emails.
3.  **Local Mock Files**:
    *   Ingests raw files (`warehouse_inventory.csv`, `sales_dashboard.json`, `news_article.txt`, `supplier_email.txt`) to simulate local systems without complex database configurations.

---

## 🤖 How Antigravity Was Used in Development

The **Antigravity** AI assistant played a key role in developing and optimizing this codebase:

1.  **Debugging & Environment Fixes**: Resolved PATH issues for Windows by locating the active Flutter SDK path (`C:\Users\Noor\source\flutter\bin`) and correcting the registry environment settings.
2.  **Data Integrity & Routing Refinement**: Audited `api_service.dart` and `main.py` to ensure robust timeout mechanisms, proper exception handling, and reliable fallback models.
3.  **Multi-Agent Coordination Design**: Assisted in structuring the 5 agents (Content Reader, Contradiction Resolver, Impact Analyzer, Decision Maker, and Outcome Reporter) to ensure clean separation of concerns.
4.  **Integration Testing**: Helped design `test_integration.py` to verify backend endpoints, mock collections, and Gmail API behaviors.

---

## 🚀 Running the Project Locally

Follow these instructions to start the entire system on a local Windows machine.

### 1. Prerequisites
*   **Python 3.12** or higher.
*   **Flutter SDK** installed (Verify with `flutter doctor`).
    *   *Note: Ensure your `Path` environment variable is updated to include the Flutter bin directory (e.g., `C:\Users\Noor\source\flutter\bin`).*

### 2. Launching the FastAPI Backend
Open PowerShell and navigate to the backend directory:
```powershell
cd E:\hacks\Tijarat-AI\tijaratAI-backend
```

Create and activate a virtual environment:
```powershell
# Create venv
python -m venv venv

# Activate venv
.\venv\Scripts\Activate.ps1
```

Install dependencies:
```powershell
pip install -r requirements.txt
```

Launch the FastAPI application:
```powershell
python main.py
```
The server will run on **`http://localhost:8000`** with live-reloader active.

### 3. Launching the Flutter Frontend
Open a new PowerShell window and navigate to the frontend directory:
```powershell
cd E:\hacks\Tijarat-AI\frontend
```

Retrieve packages:
```powershell
flutter pub get
```

Launch the application:
```powershell
# Run on Chrome
flutter run -d chrome

# Run on native Windows app
flutter run -d windows
```

---

## ⚠️ Assumptions and Limitations

1.  **State Management**: The backend utilizes an in-memory datastore (`user_store.py`) which resets upon server restart. For production environments, it is assumed this will connect directly to Google Cloud Firestore.
2.  **Ingestion Invalidation**: The data pipeline assumes that raw data logs (`warehouse_inventory.csv`, `sales_dashboard.json`) are uploaded directly to the local directory. In production, these should be streamed using Google Cloud Pub/Sub events.
3.  **Gmail Authentication**: Running real email notifications requires a valid Google Cloud OAuth `credentials.json` file in the backend directory. If missing, the execution defaults to a simulated logger.
4.  **Forex Latency**: Live currency rate fetch has a 15-second HTTP timeout limit. The system defaults to a static conversion rate (`307.8` PKR) if the request fails.
5.  **Multi-User Sandbox**: In-memory caching uses the user's phone number as a unique key, assuming a sandboxed single-server environment.