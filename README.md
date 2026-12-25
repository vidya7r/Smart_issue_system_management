# Smart Campus Issue Reporting & Management System

![React](https://img.shields.io/badge/React-19-61DAFB?logo=react&logoColor=white)
![Vite](https://img.shields.io/badge/Vite-8-646CFF?logo=vite&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-0.115+-009688?logo=fastapi&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-SQLAlchemy%202-003B57?logo=sqlite&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-Azure-7B42BC?logo=terraform&logoColor=white)

A full-stack campus facility incident reporting and management platform built with a **React + Vite** frontend, a **FastAPI + SQLite** REST API backend, and optional **Terraform** infrastructure definitions for Azure.

---

## System Architecture

```mermaid
flowchart LR
    subgraph Client["Frontend (React 19 + Vite 8)"]
        UI["DashboardView / ReportIssueView / ManageIssuesView"]
        API["api.js (fetch client)"]
        UI --> API
    end

    subgraph Server["Backend (FastAPI + Uvicorn)"]
        ROUTES["Issues & Dashboard Routers"]
        VALID["Pydantic v2 Validation & CORS"]
        ROUTES --> VALID
    end

    subgraph DB["Persistence"]
        ORM["SQLAlchemy 2 ORM"]
        SQLITE["SQLite (smart_campus.db)"]
        ORM --> SQLITE
    end

    subgraph Cloud["Cloud Infrastructure (Optional IaC)"]
        TF["Terraform (AzureRM ~> 4.0)"]
        AZ["Azure VNet, Public IP & Ubuntu 24.04 VM"]
        TF --> AZ
    end

    API -->|"HTTP / JSON REST API"| ROUTES
    VALID --> ORM
```

---

## Features Breakdown

### Dashboard (`DashboardView.jsx`)
- **Real-time KPI summary cards:** Dynamic counts for **Total**, **Pending**, **In Progress**, and **Resolved** issues fetched from `GET /api/dashboard/stats`.
- **Facility domain distribution:** Visual progress bars showing complaint counts across campus categories.
- **Urgency & quick actions:** Active ticket counts grouped by priority alongside shortcuts to file or manage complaints.
- **Recent complaints table:** Latest 6 complaints with inline status selectors and one-click detail inspection.

### Report an Issue (`ReportIssueView.jsx`)
- **Client- & server-validated form:** Captures reporter name, title, category, campus location, priority, and detailed description.
- **7 categories:** `Wi-Fi`, `Electrical`, `Water Supply`, `Classroom Equipment`, `Cleanliness`, `Maintenance`, `Other`.
- **3 priority levels:** `Low`, `Medium`, `High`.
- **14 campus location presets + custom input:** Common buildings, labs, hostels, and halls, plus a custom location input (`Other / Campus Grounds`).
- **Automatic ticket generation:** Server assigns unique ticket IDs in `SCI-YYYY-XXXX` format with UTC timestamps and displays a post-submission confirmation banner.

### Manage Issues (`ManageIssuesView.jsx`)
- **Full complaint registry:** Search by ticket ID, numeric ID, title, reporter name, location, or description.
- **Multi-facet filtering & sorting:** Filter by status, category, and priority; sort by `newest`, `oldest`, or `priority`.
- **Inline status transitions:** Update complaints directly between `Pending`, `In Progress`, and `Resolved`.
- **Detail inspection modal (`IssueDetailModal`):** Inspect complete metadata, timestamps, and full description.
- **Safe deletion (`DeleteConfirmModal`):** Accessible confirmation dialog before permanently removing records.
- **Helpful empty states:** Context-aware guidance when no complaints exist or when filters return zero matches.

### API Status & UX (`App.jsx`, `Navbar.jsx`, `Sidebar.jsx`)
- Live **API Online / API Offline** badge in the top navigation bar.
- Prominent offline error banner with a **Retry Connection** button (no silent `localStorage` fallback that could cause inconsistent data).
- Loading spinner, dismissible toast notifications, and a responsive mobile sidebar drawer.
- Development-only **Dev: Reseed SQLite** control (`import.meta.env.DEV`).

---

## Tech Stack

| Layer | Technology | Purpose |
| :--- | :--- | :--- |
| **Frontend** | React `^19.3.1`, Vite `^8.3.4`, JavaScript (ES Modules), Vanilla CSS | Responsive admin & reporting UI (zero third-party UI/icon libraries; handcrafted SVGs in `Icons.jsx`; Plus Jakarta Sans & JetBrains Mono fonts) |
| **Backend** | Python 3.12, FastAPI (`>=0.115.0`), Uvicorn (`>=0.30.0`), Pydantic v2 (`>=2.7.0`), python-dotenv (`>=1.0.0`) | REST API server, validation & interactive OpenAPI docs |
| **Database** | SQLite, SQLAlchemy 2 (`>=2.0.0`) | Persistent storage & ORM with composite indexes |
| **Testing & Linting** | pytest (`>=8.0.0`), httpx (`>=0.27.0`), ESLint (`^10.13.0`) | Automated API testing & frontend linting |
| **Infrastructure** | Terraform (`>=1.2.0`), HashiCorp AzureRM (`~>4.0`) | Azure networking & Ubuntu 24.04 LTS Linux VM provisioning |

---

## Project Structure

```text
Smart_issue_system_management/
├── frontend/                     # React + Vite frontend
│   ├── public/                   # Static public assets
│   ├── src/
│   │   ├── components/           # Badges, modals, navbar, sidebar, stats card & SVG icons
│   │   ├── constants/            # Categories, priorities, statuses & campus locations
│   │   ├── data/                 # Static reference seed dataset
│   │   ├── pages/                # DashboardView, ReportIssueView & ManageIssuesView
│   │   ├── utils/                # API client (api.js) & formatting helpers (storage.js)
│   │   ├── App.css               # Component stylesheet
│   │   ├── App.jsx               # Root state & layout coordinator
│   │   ├── index.css             # Global design system & responsive styles
│   │   └── main.jsx              # React entry point
│   ├── eslint.config.js          # ESLint configuration
│   ├── index.html                # HTML entry point
│   ├── package.json              # Frontend dependencies & scripts
│   └── vite.config.js            # Vite configuration
├── backend/                      # Python FastAPI backend
│   ├── app/
│   │   ├── routes/
│   │   │   ├── dashboard.py      # Aggregated statistics endpoint
│   │   │   └── issues.py         # CRUD, search, filter & pagination endpoints
│   │   ├── database.py           # SQLAlchemy engine & session lifecycle
│   │   ├── main.py               # FastAPI app, CORS, error handlers & lifespan
│   │   ├── models.py             # Issue ORM model & composite indexes
│   │   ├── schemas.py            # Pydantic v2 validation & response schemas
│   │   └── seed.py               # Development-only database seed utility
│   ├── tests/                    # Automated pytest suite
│   │   ├── conftest.py           # Isolated temporary SQLite test DB fixtures
│   │   ├── test_dashboard.py     # Dashboard stats tests
│   │   ├── test_health.py        # Health endpoint test
│   │   └── test_issues.py        # Issues CRUD, filtering, validation & persistence tests
│   ├── requirements.txt          # Python dependencies
│   └── README.md                 # Backend-specific documentation
├── terraform/                    # Azure Infrastructure as Code (optional)
│   ├── main.tf                   # Central India Resource Group, VNet, Subnet, Public IP & NIC
│   └── vm-southindia.tf          # South India networking & Ubuntu 24.04 LTS VM
├── .gitignore
└── README.md
```

---

## Getting Started

### Prerequisites
- **Node.js** 18+ and **npm**
- **Python** 3.10+ (tested on 3.12)
- **Git**
- *(Optional)* **Terraform** `>= 1.2.0` and **Azure CLI** for cloud provisioning

### 1. Clone the Repository

```bash
git clone https://github.com/vidya7r/Smart_issue_system_management.git
cd Smart_issue_system_management
```

### 2. Backend Setup (Terminal 1)

**Windows PowerShell:**

```powershell
cd backend
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
# Create backend/.env using the template in "Environment Variables" below
python -m app.seed
uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
```

> **macOS / Linux:** Activate the virtual environment with `source venv/bin/activate`.

Once running:
- **API Base URL:** `http://127.0.0.1:8000`
- **Swagger UI:** `http://127.0.0.1:8000/docs`
- **ReDoc:** `http://127.0.0.1:8000/redoc`
- **Health Check:** `http://127.0.0.1:8000/health`

### 3. Frontend Setup (Terminal 2)

```powershell
cd frontend
# Create frontend/.env using the template in "Environment Variables" below
npm install
npm run dev
```

Open the portal at `http://localhost:5173`.

---

## Environment Variables

Copy `backend/.env.example` to `backend/.env` and `frontend/.env.example` to `frontend/.env` (or use the templates below). Actual `.env` files are excluded from Git via `.gitignore`.

### Backend (`backend/.env`)

```env
DATABASE_URL=sqlite:///./smart_campus.db
CORS_ORIGINS=http://localhost:5173,http://127.0.0.1:5173,http://localhost:3000
SEED_ON_STARTUP=true
SQL_ECHO=false
ENVIRONMENT=development
```

| Variable | Default / Example | Description |
| :--- | :--- | :--- |
| `DATABASE_URL` | `sqlite:///./smart_campus.db` | SQLAlchemy database connection URL |
| `CORS_ORIGINS` | `http://localhost:5173,http://127.0.0.1:5173,http://localhost:3000` | Comma-separated allowed browser origins |
| `SEED_ON_STARTUP` | `false` *(set `true` for local dev)* | Automatically seed sample issues on startup if the DB is empty |
| `SQL_ECHO` | `false` | Enable SQLAlchemy SQL query logging |
| `ENVIRONMENT` | `development` | Set to `production` to disable `POST /api/dev/reset-seed` |

### Frontend (`frontend/.env`)

```env
VITE_API_BASE_URL=http://localhost:8000
```

| Variable | Default / Example | Description |
| :--- | :--- | :--- |
| `VITE_API_BASE_URL` | `http://localhost:8000` | Base URL of the FastAPI backend API |

---

## API Reference & Validation

### Endpoints

| Method | Endpoint | Parameters / Body | Description |
| :--- | :--- | :--- | :--- |
| `GET` | `/health` | None | Returns API health status, service name, and version |
| `GET` | `/api/dashboard/stats` | None | Returns total, pending, in-progress, resolved, category & priority counts, plus latest 6 issues |
| `GET` | `/api/issues` | `search`, `status`, `category`, `priority`, `sort_by`, `page`, `page_size` | Lists issues with filtering, search, sorting (`newest`, `oldest`, `priority`), and pagination |
| `GET` | `/api/issues/{identifier}` | Numeric DB `id` or ticket ID (`SCI-YYYY-XXXX`) | Retrieves a single complaint (`404` if not found) |
| `POST` | `/api/issues` | JSON payload (see below) | Validates and creates a new complaint (`201 Created`) |
| `PATCH` | `/api/issues/{identifier}` | Partial JSON fields / `status` | Updates allowed complaint fields and resolution status |
| `DELETE` | `/api/issues/{identifier}` | Numeric DB `id` or ticket ID | Permanently deletes a complaint |
| `POST` | `/api/dev/reset-seed` | None | Development-only database reset and reseed (`403` in production) |

### Validation Rules (`backend/app/schemas.py`)

| Field | Constraints |
| :--- | :--- |
| `student_name` *(alias: `studentName`)* | Required on create, 2–100 chars, whitespace-trimmed |
| `title` | Required on create, 5–200 chars, whitespace-trimmed |
| `description` | Required on create, 10–5000 chars, whitespace-trimmed |
| `location` | Required on create, 2–150 chars, whitespace-trimmed |
| `category` | Must be one of: `Wi-Fi`, `Electrical`, `Water Supply`, `Classroom Equipment`, `Cleanliness`, `Maintenance`, `Other` |
| `priority` | Must be one of: `Low`, `Medium`, `High` *(default: `Medium`)* |
| `status` | Must be one of: `Pending`, `In Progress`, `Resolved` *(set to `Pending` on create)* |

### Example `POST /api/issues` Request

```json
{
  "student_name": "Aarav Sharma",
  "title": "Wi-Fi router dropouts in CS Lab 304",
  "description": "The primary access point disconnects every 10-15 minutes during lab sessions.",
  "category": "Wi-Fi",
  "location": "Academic Block B - CS Lab 304",
  "priority": "High"
}
```

### Example `201 Created` Response

```json
{
  "id": 1,
  "ticket_id": "SCI-2026-1048",
  "student_name": "Aarav Sharma",
  "title": "Wi-Fi router dropouts in CS Lab 304",
  "description": "The primary access point disconnects every 10-15 minutes during lab sessions.",
  "category": "Wi-Fi",
  "location": "Academic Block B - CS Lab 304",
  "priority": "High",
  "status": "Pending",
  "created_at": "2026-10-27T09:15:00+00:00",
  "updated_at": "2026-10-27T09:15:00+00:00",
  "studentName": "Aarav Sharma",
  "ticketId": "SCI-2026-1048",
  "createdAt": "2026-10-27T09:15:00+00:00",
  "updatedAt": "2026-10-27T09:15:00+00:00"
}
```

---

## Database Schema & Seeding

- **Database file:** `backend/smart_campus.db` (created automatically on first startup).
- **Table `issues` columns:** `id` (PK, auto-increment), `ticket_id` (unique, indexed), `student_name`, `title`, `description`, `category`, `location`, `priority`, `status`, `created_at` (UTC), `updated_at` (UTC).
- **Composite indexes:** `ix_issues_status_created_at` (`status`, `created_at`) and `ix_issues_category_priority` (`category`, `priority`).
- **Automatic initialization:** Tables and indexes are created on startup via `Base.metadata.create_all` without dropping or resetting existing records.
- **Idempotent seeding:** `python -m app.seed` inserts sample complaints **only if the table is empty**.
- **Development reset:** `python -m app.seed --reset` clears and repopulates sample complaints for local testing.
- **Production safety:** Setting `ENVIRONMENT=production` blocks `POST /api/dev/reset-seed` with `403 Forbidden`, and `SEED_ON_STARTUP` should be set to `false`.

---

## Testing & Build Verification

### Backend Automated Tests (`pytest`)

Runs **11 tests** across `test_health.py`, `test_issues.py`, and `test_dashboard.py` against an isolated temporary SQLite database (`test_smart_campus.db`) so your development database is untouched:

```powershell
cd backend
pytest -v
```

### Frontend Lint, Build & Preview

```powershell
cd frontend
npm run lint
npm run build
npm run preview
```

---

## Azure Infrastructure (Terraform)

The `terraform/` directory contains Infrastructure-as-Code definitions using `hashicorp/azurerm` (`~> 4.0`) with Terraform `>= 1.2.0`:

| File | Region | Provisioned Resources |
| :--- | :--- | :--- |
| `terraform/main.tf` | Central India | Resource Group (`rg-smart-campus-dev`), Virtual Network (`vnet-smart-campus-dev`, `10.0.0.0/16`), Subnet (`snet-smart-campus-dev`, `10.0.1.0/24`), Standard Static Public IP (`pip-smart-campus-dev`), Network Interface (`nic-smart-campus-dev`) |
| `terraform/vm-southindia.tf` | South India | Resource Group (`rg-smart-campus-vm-southindia`), Virtual Network (`vnet-smart-campus-southindia`, `10.1.0.0/16`), Subnet (`snet-smart-campus-southindia`, `10.1.1.0/24`), Standard Static Public IP (`pip-smart-campus-southindia`), Network Interface (`nic-smart-campus-southindia`), Ubuntu 24.04 LTS Linux VM (`vm-smart-campus-southindia`, `Standard_B2s_v2`, SSH key auth via `~/.ssh/id_ed25519.pub`) |

```powershell
cd terraform
terraform init
terraform plan
terraform apply
```

> **Note:** Authenticate with `az login` and configure your Azure subscription via the `ARM_SUBSCRIPTION_ID` environment variable rather than hardcoding subscription IDs or committing `.tfplan` / `.tfstate` files. Ensure `~/.ssh/id_ed25519.pub` exists before applying `vm-southindia.tf`.

---

## Security & Limitations

> [!WARNING]
> **Authentication & Authorization Not Yet Implemented**  
> This version enforces Pydantic input validation, SQLAlchemy parameterized queries (SQL injection protection), and configurable CORS allowlisting. However, **user authentication (JWT / OAuth2) and role-based access control (RBAC) are not yet implemented**. Do not expose this API to public production networks without placing it behind an authentication gateway, reverse proxy, or VPN.

---

## Roadmap

- [ ] Add JWT / OAuth2 authentication and role-based access control (student vs. administrator)
- [ ] Support photo/file attachments for reported campus issues
- [ ] Add email or webhook notifications on ticket creation and status changes
- [ ] Add Dockerfiles, Docker Compose, and CI/CD pipelines (GitHub Actions / Jenkins)
- [ ] Configure Terraform remote state and parameterize variables (`variables.tf`)
