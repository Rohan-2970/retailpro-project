# RetailPro — Retail Sales & Inventory Management

An advanced full-stack retail operations project using MySQL 8, Node.js, Express, React and Recharts. MySQL is the system of record for products, inventory, orders, payments and reporting.

## Features
- Relational schema with foreign keys, CHECK constraints, indexes and generated columns.
- Inventory and order processing in database transactions with row-level locking.
- JWT employee authentication and role-aware product creation.
- Dashboard KPIs, monthly revenue chart, product inventory and recent orders.
- Analytics SQL using CTEs, window functions, aggregation and views.

## Repository layout
```
retailpro/
  database/       # schema, seed data, views, routines, analytics
  backend/        # Express REST API
  frontend/       # React/Vite application
  docs/           # design and setup notes
```

## Prerequisites
- MySQL Server 8.0+
- Node.js 20+
- npm and Git

## 1. Create the database
Open MySQL Workbench or mysql CLI and execute these scripts in order:
1. `database/01_schema.sql`
2. `database/05_seed.sql`
3. `database/02_views.sql`
4. `database/04_routines.sql`
5. `database/06_validation.sql` (optional data-quality checks)

Then run `database/03_analytics.sql` whenever you want to execute the analytics examples.

## 2. Configure and run the API
```bash
cd backend
cp .env.example .env
# Edit .env with your local MySQL credentials and a long random JWT_SECRET
npm install
npm run dev
```
Health check: `http://localhost:4000/api/health`.

### Create a demo employee password hash
The seed file deliberately contains a placeholder hash. Generate a bcrypt hash locally:
```bash
node --input-type=module -e "import bcrypt from 'bcryptjs'; console.log(await bcrypt.hash('RetailPro@123', 10));"
```
Copy the output into the `password_hash` field for `aarav@retailpro.demo`:
```sql
USE retailpro;
UPDATE employees SET password_hash='PASTE_BCRYPT_HASH_HERE' WHERE email='aarav@retailpro.demo';
```
Demo password after this setup: `RetailPro@123`. Change it before using any shared or deployed environment.

## 3. Run the frontend
```bash
cd frontend
npm install
# Optional: create .env with VITE_API_URL=http://localhost:4000/api
npm run dev
```
Open the Vite URL, normally `http://localhost:5173`.

## API endpoints
| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/health` | API/database health |
| POST | `/api/auth/login` | Employee login |
| GET | `/api/dashboard/summary` | Store KPIs and monthly revenue |
| GET | `/api/products?search=mouse&page=1&limit=20` | Search and paginate products |
| POST | `/api/products` | Create product (admin/manager) |
| GET | `/api/orders` | Recent store orders |
| POST | `/api/orders` | Create order, decrement stock and record payment atomically |

All endpoints except health and login require `Authorization: Bearer <token>`.

## Important business rules
- Selling price must be greater than or equal to unit cost.
- Inventory cannot become negative.
- Order creation locks stock rows, checks availability and commits order lines, stock movements and payment together.
- Failed order creation rolls back all changes.
- The current demo applies an 18% tax rate. Replace it with jurisdiction-appropriate configurable tax rules before production use.
- Payment success is simulated in this learning project; do not treat it as a real payment gateway integration.

## SQL learning path
Start with `database/01_schema.sql` and identify each primary/foreign key. Then inspect the views and routines. Run `03_analytics.sql` query-by-query, explain each query plan using `EXPLAIN ANALYZE`, and compare indexed versus non-indexed filters.

## Security and production hardening
This is an educational starter, not a production-certified POS. Before deployment add password provisioning/reset, refresh-token strategy, audit logging, request validation, CSRF strategy if using cookies, secrets management, backups, migrations, payment gateway verification, tax configuration and comprehensive tests. Never commit `.env`.
