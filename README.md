# Peripherals — Inventory Management System

Full-stack inventory management application built with **FastAPI**, **SQLAlchemy**, **PostgreSQL**, and **React (Vite)**.

Designed for managing products, categories, suppliers, customers, purchases, sales, and real-time stock tracking with JWT authentication and role-based access control.

## Tech Stack

- **Backend:** Python, FastAPI, SQLAlchemy 2.0, Pydantic, PostgreSQL (`psycopg`), JWT (`PyJWT`), Argon2 (`argon2-cffi`), managed with `uv`
- **Frontend:** React 19, React Router 7, Vite, Lucide Icons, plain CSS with custom design tokens

## Project Status

- **Backend API (~90% complete):** Full REST API with interactive Swagger docs (`/docs`) covering authentication, role-based users (`owner` / `user`), categories, suppliers, customers, products, inventory filtering & pagination, purchases (with cancellation & stock reversal), sales, and atomic stock movements.
- **Frontend UI (core flows complete):**
  - **Implemented:** JWT login & protected routing, sidebar profile & logout, Dashboard with live low-stock alerts and quick product creation, and full Products management (paginated table, search, category/supplier/status/low-stock filters, create/edit dialog, details view, activate/deactivate toggle).
  - **Planned (visible as disabled in navigation):** Inventory adjustments, Purchases, Sales, Suppliers, Customers, and Users & Settings pages.

## Repository Structure

```text
Inventory/
├── backend/       # FastAPI + SQLAlchemy + PostgreSQL REST API (see backend/README.md)
├── frontend/      # React + Vite web application (see frontend/README.md)
└── seed.sql       # Optional PostgreSQL seed script with realistic demo data
```

## Quick Start

### Prerequisites

- [uv](https://docs.astral.sh/uv/) (manages Python & backend dependencies)
- [Node.js](https://nodejs.org/) (v20.19+ or v22.12+, required by Vite) & npm
- A running PostgreSQL instance with an empty database (e.g. `inventory`)
- The PostgreSQL `psql` client (only needed to load the demo dataset)

### 1. Backend Setup

```bash
git clone https://github.com/for-fahad-ahmed/Inventory.git
cd Inventory/backend
uv sync
cp .env.example .env
```

Edit `backend/.env` with your PostgreSQL connection string and a JWT secret (generate one with `openssl rand -hex 32`):

```env
DATABASE_URL=postgresql+psycopg://username:password@localhost:5432/inventory
SECRET_KEY=replace_with_a_secure_secret_key
```

Create the database tables:

```bash
uv run python -m backend.init_db
```

Then either **load the demo dataset** (recommended for a quick preview — creates 120 products, 12 categories, 15 suppliers, 100 customers, purchases, and sales):

```bash
psql postgresql://username:password@localhost:5432/inventory -f ../seed.sql
```

> **Demo login:** username `owner`, password `Password123!`
>
> Note: `seed.sql` wipes all existing rows before inserting the demo data.

Or **create a fresh owner account** manually:

```bash
uv run python -m backend.create_owner
```

> Phone numbers must be in international format without `+` or spaces: `92` followed by 10 digits (e.g. `923001234567`). Passwords need at least 8 characters.

Start the API server:

```bash
uv run uvicorn backend.main:app --reload
```

- API: `http://localhost:8000`
- Interactive Swagger docs: `http://localhost:8000/docs`

### 2. Frontend Setup

In a second terminal:

```bash
cd Inventory/frontend
npm install
cp .env.example .env
npm run dev
```

Open `http://localhost:5173` and sign in.

> `frontend/.env` defaults to `VITE_API_URL=http://localhost:8000`. If you run the backend on a different host or port, update `VITE_API_URL` and add the frontend origin to `origins` in `backend/src/backend/main.py`.

## Detailed Guides

- [Backend README](backend/README.md) — environment variables, API structure, and database notes
- [Frontend README](frontend/README.md) — scripts, environment config, and component layout
