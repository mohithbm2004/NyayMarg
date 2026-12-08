# NyayMarg Backend API

Production-grade REST API for the **NyayMarg** AI-Powered Legal Case Analysis & Prediction System. Built with FastAPI, Async SQLAlchemy 2.0, asyncpg, Alembic, and Azure PostgreSQL.

**Live Production API**: [https://justicegraph-api.mangodune-849f67c0.centralindia.azurecontainerapps.io/](https://justicegraph-api.mangodune-849f67c0.centralindia.azurecontainerapps.io/)
**Interactive Swagger Docs**: [https://justicegraph-api.mangodune-849f67c0.centralindia.azurecontainerapps.io/docs](https://justicegraph-api.mangodune-849f67c0.centralindia.azurecontainerapps.io/docs)

---

## 🗄️ Database Migration Workflow (Alembic)

NyayMarg uses **Alembic** to handle database migrations. Tables are no longer auto-created via `Base.metadata.create_all()` in production, enabling zero-downtime schema evolution.

### Migration Commands Summary

| Action | Makefile Command | PowerShell Command | CLI Direct Command |
| :--- | :--- | :--- | :--- |
| **Create Migration** | `make makemigrations MSG="description"` | `.\scripts\migrate.ps1 makemigrations "description"` | `alembic revision --autogenerate -m "description"` |
| **Apply Migrations** | `make migrate` | `.\scripts\migrate.ps1 migrate` | `alembic upgrade head` |
| **Rollback 1 Step** | `make rollback` | `.\scripts\migrate.ps1 rollback` | `alembic downgrade -1` |
| **Stamp Head** | `make stamp` | `.\scripts\migrate.ps1 stamp` | `alembic stamp head` |
| **View History** | `make history` | `.\scripts\migrate.ps1 history` | `alembic history --verbose` |
| **Current Revision** | `make current` | `.\scripts\migrate.ps1 current` | `alembic current` |

---

## ⚙️ Environment Variables & Behavior

### `RUN_MIGRATIONS` Configuration

- **Development (`RUN_MIGRATIONS=true`)**:
  When the application starts up (e.g., via `uvicorn app.main:app`), it automatically checks `RUN_MIGRATIONS`. If `true`, the lifespan handler executes `alembic upgrade head` programmatically before serving requests.

- **Production (`RUN_MIGRATIONS=false`)**:
  In production environments (e.g., Azure Container Apps), container startup **skips** migration execution. Migrations are executed as a separate step in the CI/CD pipeline prior to container deployment.

---

## 🔒 Azure PostgreSQL Flexible Server Compatibility

- **SSL Handling**: `migrations/env.py` uses the shared `_prepare_db_connection()` utility from `app.database`. It automatically sanitizes the `DATABASE_URL` by stripping invalid query parameters (such as `sslmode`) and injects a custom `ssl.SSLContext` required by Azure PostgreSQL Flexible Server.
- **Existing Database Preservation**: If deploying to an existing Azure PostgreSQL database where tables were created previously via `create_all()`, execute `alembic stamp head` once to register the initial schema version without attempting to re-create existing tables.

---

## 🚀 GitHub Actions CI/CD Deployment Order

The CI/CD pipeline (`.github/workflows/deploy.yml`) follows strict deployment ordering:

1. **Run Unit & Integration Tests** (`pytest`)
2. **Run Alembic Migrations** (`alembic upgrade head` against Azure PostgreSQL)
3. **Build Docker Image**
4. **Push Docker Image to Azure Container Registry (ACR)**
5. **Deploy Updated Image to Azure Container Apps**

---

## 🛠️ Local Development Setup

1. **Clone repository & set up environment**:
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: .\venv\Scripts\activate
   pip install -r requirements.txt
   ```
2. **Configure `.env`**:
   Copy `.env.example` to `.env` and set `DATABASE_URL` and `RUN_MIGRATIONS=true`.

3. **Apply initial migrations**:
   ```bash
   alembic upgrade head
   ```

4. **Start API Server**:
   ```bash
   uvicorn app.main:app --reload
   ```
