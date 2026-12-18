# Inventory Frontend

Web interface for the Peripherals Inventory Management System, built with React 19, React Router 7, and Vite.

## Requirements

- [Node.js](https://nodejs.org/) (v20.19+ or v22.12+, required by Vite)
- The backend API running locally (see [../backend/README.md](../backend/README.md))

## Setup

```bash
cd Inventory/frontend
npm install
cp .env.example .env
```

`frontend/.env` configuration:

| Variable       | Default                 | Description                     |
|----------------|-------------------------|---------------------------------|
| `VITE_API_URL` | `http://localhost:8000` | Base URL of the FastAPI backend |

## Scripts

Run all commands from the `frontend/` directory:

```bash
npm run dev      # Start Vite dev server (http://localhost:5173)
npm run build    # Build production bundle into dist/
npm run preview  # Preview the production build locally
npm run lint     # Run ESLint
```

## Project Layout

```text
frontend/
├── index.html
├── package.json
├── vite.config.js
├── .env.example
└── src/
    ├── main.jsx          # React entry point
    ├── App.jsx           # Route definitions & auth guards
    ├── AppLayout.jsx     # Shared sidebar + main content layout
    ├── api/              # Fetch wrappers for backend endpoints
    │   ├── client.js     # Centralized API_URL config
    │   ├── auth.js
    │   ├── categories.js
    │   ├── inventory.js
    │   ├── products.js
    │   └── suppliers.js
    ├── components/       # Reusable UI components (DataTable, Dialogs, Pagination, Toast)
    ├── pages/            # Route pages (Login, Dashboard, Products, Sidebar)
    └── styles/           # Component and page stylesheets
```

## Notes

- **Implemented screens:** Login, Dashboard (low-stock overview + quick add product), and Products (search, filters,
  pagination, create/edit/view details, activate/deactivate).
- **Planned screens:** Inventory, Purchases, Sales, Suppliers, Customers, and Users & Settings are currently disabled in
  the UI while their frontend views are built out.
