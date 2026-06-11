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
- Role-based placeholder navigation
- Public, user dashboard, QR, shop, cart, order, support, legal, security, and admin UI skeletons
- FastAPI module scaffold and health endpoint

Not implemented yet:

- Real database models and migrations
- Real JWT login and OTP
- API integration from Flutter
- Payment gateway logic
- Push notification integration
- Camera/QR scanner native integration
- Docker, by requirement
