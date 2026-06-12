# Jogajog Platform

Monorepo for one Flutter app and one FastAPI backend.

## Structure

```text
jogajog-platform/
├── app/       # Flutter app for public, user, security, admin, and super admin roles
└── backend/   # FastAPI backend scaffold
```

There is no separate admin Flutter app. Admin and super admin screens live inside `app/` and are selected through role-based navigation. The backend will enforce real permissions using JWT claims and RBAC.

## Flutter App

```sh
cd app
flutter pub get
flutter run
```

For browser preview:

```sh
flutter run -d chrome
```

## One Command Dev Run

```sh
cd jogajog-platform
./dev.sh
```

This stops any existing FastAPI listener on the backend port, stops any existing `flutter run`, installs backend requirements if needed, creates the default local PostgreSQL role/database, runs Alembic migrations, seeds local development data, starts FastAPI, and launches the Flutter app on Chrome.

Seeded local users:

```text
Super admin: superadmin@jogajog.local / secret123
Admin:       admin@jogajog.local / secret123
Admin 2:     ops.admin@jogajog.local / secret123
User:        rahim@jogajog.local / secret123
User 2:      mita@jogajog.local / secret123
Security:    guard@jogajog.local / secret123
Security 2:  guard.babu@jogajog.local / secret123
Pending examples: sabbir@jogajog.local and guard.salma@jogajog.local
```

Seeded QR activation serial:

```text
JQ-NEW-00001
```

## Backend

```sh
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload
```

Open `http://127.0.0.1:8000/docs` for API docs.

## Current Scope

Implemented now:

- Single Flutter app structure
- Backend-connected role-based navigation
- Bangladesh-inspired green/red production UI foundation
- Public, user dashboard, QR, shop, cart, order, support, legal, security, and admin UI skeletons
- Responsive admin-style layout inside the same app
- Centralized reusable widgets, status states, and mock data
- FastAPI backend with local PostgreSQL, Alembic migrations, JWT auth, RBAC dependencies, and MVP APIs
- Idempotent backend seed data for super admin, admins, security staff, users, products, carts, orders, QR, visitors, notifications, coupons, banners, and settings

Not implemented yet:

- OTP
- Payment gateway logic
- Push notification integration
- Camera/QR scanner native integration
- Docker, by requirement
