# NyayMarg - AI-Powered Legal Intelligence Platform

NyayMarg is a modern, mobile-first legal intelligence and case analytics platform built with **Flutter** and powered by **FastAPI**, **Azure Container Apps**, **Azure PostgreSQL**, and **Google Gemini AI**. 

It integrates live Indian judicial datasets, machine learning court risk models, and generative AI to predict case outcomes, estimate pendency delays, analyze precedent backlogs, and provide live AI legal counsel.

---

## 🌟 Core Capabilities

- **Case Outcome & Risk Predictor**: Multi-variable ML ensemble predicting case success probability, disposal timeline (days), and risk scoring paired with Gemini-generated strategic briefs.
- **Precedent & Judgment Explorer**: Blended search engine covering **3+ Crore Indian judgments** (via Indian Kanoon), CourtListener precedents, and local case databases.
- **Court Backlog & Pendency Heatmap**: Live court risk assessment, backlog metrics, infrastructure scores, and judge performance leaderboards.
- **NyayMitra AI Legal Counsel**: Intelligent conversational agent powered by Gemini AI with automatic CNR number extraction and live case status enrichment.
- **Live External APIs Hub**: Unified testing interface for Indian Kanoon, eCourts India, eCourts Web, and CourtListener endpoints.
- **Analytical Dashboards**: Real-time visualization of case duration trends, judge velocity, outcome distribution, and regional legal heatmaps.

---

## 🏗️ System Architecture

```mermaid
flowchart TD
    subgraph Client["Flutter Mobile & Web Client"]
        UI["Flutter UI Components"]
        ApiClient["ApiClient / ApiService"]
        CourtsService["CourtsApiService"]
    end

    subgraph Cloud["Azure Cloud Infrastructure"]
        API["JusticeGraph REST API (Azure Container Apps)\nhttps://justicegraph-api.mangodune-849f67c0.centralindia.azurecontainerapps.io"]
        DB[(Azure PostgreSQL Database\njusticegraph-db2)]
        ML["ML Ensemble Engine\n(Random Forest + Logistic Regression)"]
    end

    subgraph External["AI & External Legal APIs"]
        Gemini["Google Gemini 2.5 Flash AI"]
        IK["Indian Kanoon API\n(3Cr+ Judgments)"]
        ECI["eCourts India / ECI API"]
        CL["CourtListener API"]
    end

    UI --> ApiClient
    UI --> CourtsService
    ApiClient -->|"HTTPS REST Calls"| API
    CourtsService -->|"HTTPS REST Calls"| API

    API -->|"Async SQLAlchemy / asyncpg"| DB
    API -->|"Execute Prediction Models"| ML
    API -->|"Fetch Judgments & Documents"| IK
    API -->|"Fetch Live Case Status & Causelists"| ECI
    API -->|"Fetch US / International Precedents"| CL

    UI -->|"Direct AI Counsel & Strategic Briefs"| Gemini
```

---

## 🔄 Platform Workflow Diagrams

### 1. Case Outcome & Delay Prediction Workflow

```mermaid
flowchart LR
    A["User Inputs Case & Court Details"] --> B["API Service /predict/"]
    B --> C["ML Ensemble Model"]
    C --> D["Compute Win Probability & Duration (Days)"]
    D --> E["Gemini 2.5 Flash Engine"]
    E --> F["Generate AI Strategic Legal Brief"]
    F --> G["Render Prediction Dashboard & Recommendations"]
```

### 2. Precedent Search & AI Summarization Flow

```mermaid
flowchart TD
    A["User Search Query"] --> B["Precedent Search API"]
    B --> C{"Select Source"}
    C -->|"Indian Kanoon"| D["Query 3Cr+ Judgments"]
    C -->|"CourtListener"| E["Query Global Precedents"]
    C -->|"Local DB"| F["Query NyayMarg Database"]
    D --> G["Aggregate Blended Results"]
    E --> G
    F --> G
    G --> H["Select Document / Judgment"]
    H --> I["Fetch Full Text / Fragment"]
    I --> J["AI Summarizer Engine"]
    J --> K["Display 3-Bullet Strategic Legal Summary"]
```

### 3. NyayMitra AI Legal Counsel & Live CNR Lookup Flow

```mermaid
flowchart TD
    A["User Types Prompt in NyayMitra Chat"] --> B["Regex CNR & Citation Extractor"]
    B --> C{"CNR Detected?"}
    C -->|"Yes"| D["Fetch Live Hearing Status (/eci/case/{cnr})"]
    C -->|"No"| E["Process Query Context"]
    D --> F["Inject Live Case Metadata into Prompt Context"]
    E --> G["Stream Context to Gemini AI Model"]
    F --> G
    G --> H["Render Actionable AI Legal Counsel Response"]
```

### 4. Court Explorer & Pendency Risk Assessment Flow

```mermaid
flowchart TD
    A["Select State / Court Type Filter"] --> B["Fetch /courts/ & /stats/risk-map"]
    B --> C["Query Backlog, Disposal Rate & Infrastructure Score"]
    C --> D["Calculate Risk Score (High / Medium / Low)"]
    D --> E["Render Interactive Regional Risk Heatmap"]
    D --> F["Populate Judge Leaderboard & Performance Stats"]
```

---

## 🛠️ Technology Stack

| Layer | Technology |
| :--- | :--- |
| **Frontend** | Flutter 3.x, Dart, Provider / Custom BLoC, Google Fonts |
| **Backend API** | FastAPI (Python), Azure Container Apps |
| **Database** | PostgreSQL, asyncpg, SQLAlchemy (Azure Database for PostgreSQL) |
| **AI / Generative** | Google Gemini 2.5 Flash (`google_generative_ai`) |
| **Machine Learning**| Scikit-learn (Random Forest, Logistic Regression), NumPy, Pandas |
| **External Legal Data**| Indian Kanoon API, eCourts India (ECI), eCourts Web (ECW), CourtListener |

---

## 📁 Project Structure

```
NyayMarg/
├── lib/
│   ├── api/                  # Base API HTTP client & secure storage
│   ├── core/                 # AppConstants, theme, exceptions, unified ApiService
│   ├── models/               # Data models (Cases, Courts, Judges, Predictions)
│   ├── providers/            # State management providers
│   ├── screens/              # UI screens & modules
│   │   ├── auth/             # Login & Registration screens
│   │   ├── chat/             # NyayMitra AI Chat screen
│   │   ├── courts/           # Court Explorer & Pendency screens
│   │   ├── dashboard/        # Analytics & Metrics Dashboard
│   │   ├── home/             # Home Dashboard
│   │   ├── jc/               # Live External APIs Hub
│   │   ├── precedents/       # Precedents & Judgment Search
│   │   ├── predictor/        # Multi-step ML Case Predictor
│   │   └── summarize/        # AI Legal Text Summarizer
│   ├── services/             # Dedicated API services (Courts, Prediction, etc.)
│   ├── theme/                # Color palettes, typography, custom design system
│   └── widgets/              # Reusable UI widgets & components
├── .env                      # Environment variables configuration
├── pubspec.yaml              # Flutter dependencies and assets configuration
└── README.md                 # Project documentation
```

---

## ⚙️ Environment Configuration

Create a `.env` file at the root of the project:

```properties
# Gemini AI Key
GEMINI_API_KEY=your_gemini_api_key_here

# Backend API Endpoint
API_BASE=https://justicegraph-api.mangodune-849f67c0.centralindia.azurecontainerapps.io

# PostgreSQL Database Connection
DATABASE_URL=postgresql+asyncpg://postgres:YourPassword123@justicegraph-db2.postgres.database.azure.com:5432/nyaymarg?ssl=require
```

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.19 or higher)
- [Dart SDK](https://dart.dev/get-sdk) (v3.3 or higher)
- Chrome Browser (for web testing) or Android Studio / Xcode (for mobile emulators)

### Installation Steps

1. **Clone the Repository**:
   ```bash
   git clone git@github.com:Tusharr06/NyayMarg.git
   cd NyayMarg
   ```

2. **Set up Environment Variables**:
   Copy `.env` and configure your API keys and endpoints.

3. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

4. **Run the Application**:
   - On Web (Chrome):
     ```bash
     flutter run -d chrome
     ```
   - On Mobile Emulator / Device:
     ```bash
     flutter run
     ```

---

## 📡 Primary API Endpoints

The backend API is deployed at `https://justicegraph-api.mangodune-849f67c0.centralindia.azurecontainerapps.io`.

| Category | Endpoint | Description |
| :--- | :--- | :--- |
| **Health** | `GET /health` | Health check endpoint |
| **Auth** | `POST /api/v1/auth/login` | User authentication |
| **Auth** | `POST /api/v1/auth/register` | Register new user account |
| **Predictions** | `POST /api/v1/predict/` | ML Case outcome & timeline prediction |
| **Predictions** | `POST /api/v1/predict/court-risk` | Court pendency & risk calculation |
| **Courts** | `GET /api/v1/courts/` | List and filter courts |
| **Courts** | `GET /api/v1/courts/stats/risk-map` | Regional court risk heatmap data |
| **Judges** | `GET /api/v1/judges/leaderboard` | Top judge performance leaderboard |
| **Indian Kanoon** | `GET /api/v1/ik/search` | Search judgments across 3Cr+ documents |
| **Indian Kanoon** | `GET /api/v1/ik/doc/{doc_id}` | Fetch full judgment verbatim text |
| **Analytics** | `GET /api/v1/analytics/overview` | Systemic analytics metrics |
