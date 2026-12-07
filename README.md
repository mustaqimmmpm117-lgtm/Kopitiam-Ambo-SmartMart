# KOPITIAM AMBO (Quick-Order System)

A digital **Quick-Order** system designed for F&B operations (**Kopitiam Ambo**), built using a **3-Tier Containerized Microservices** architecture (Flutter Mobile App, Node.js Express REST API, and PostgreSQL Database).

---

## 1. Key Features

### A. Role-Based Authentication (`AuthPage`)
* **Login & Customer Registration**: New customers can create an account (*Sign Up*) or log in directly to the ordering menu, while store operators are routed straight to the inventory management panel.

### B. Customer View
* **Visual Menu Catalog**: Displays menu items with images, pricing, real-time stock status, instant search, and category filtering (*All, Food, Drinks, Snacks*).
* **Cart & Pickup Scheduling**: Allows customers to adjust item quantities and specify a pickup time (`HH:MM`) to minimize counter congestion.
* **Sold-Out Race Condition Prevention**: Implements PostgreSQL row-level locking (`BEGIN ... SELECT ... FOR UPDATE ... COMMIT`) so concurrent orders cannot oversell available stock.

### C. Store Operator Panel
* **Inventory & Pricing Control**: Quickly increment or decrement stock (`+` / `-`), update item prices, edit image URLs, or toggle *Sold Out* status.
* **Add New Menu Items**: Dedicated form to add new food, drinks, or snacks to the live catalog.
* **Order Status Management**: Updates customer order progression (`Pending` -> `Preparing` -> `Ready` -> `Completed`).

---

## 2. Technology Stack & DevOps Architecture
* **Frontend**: Flutter (Dart, Material 3, HTTP REST Client)
* **Backend**: Node.js 20, Express.js, `pg` (PostgreSQL Pool), Jest & ESLint
* **Database**: PostgreSQL 16 (Alpine) with persistent named volume (`smartmart_pgdata`) and automated schema initialization (`database/init.sql`)
* **Containerization**: Multi-stage `Dockerfile` (running as non-root `node` user) & `docker-compose.yml` with service `healthcheck` and `depends_on`
* **CI/CD & Registry**: GitHub Actions (`npm run lint`, `npm test`, `docker build` pushed to **GHCR**, `flutter analyze`, `flutter test`, and mobile build artifact upload)

---

## 3. Running the Project Locally

### Prerequisites
* Docker Desktop (running)
* Flutter SDK with Android Emulator or Google Chrome

### Step 1: Configure Environment Variables
Copy `.env.example` to `.env` in the project root directory:
```bash
cp .env.example .env