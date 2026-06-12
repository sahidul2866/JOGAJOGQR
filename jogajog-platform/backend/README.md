# Jogajog Backend

FastAPI backend scaffold for the Jogajog platform.

## Run Locally

```sh
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload
```

For local development with the default `.env.example` database credentials, the repo-level `../dev.sh` command creates the `jogajog` PostgreSQL role/database if missing, then runs Alembic.

It also runs the idempotent seed script:

```sh
.venv/bin/python -m app.seed
```

Seeded users:

```text
Super admin: superadmin@jogajog.local / secret123
Admin:       admin@jogajog.local / secret123
Admin 2:     ops.admin@jogajog.local / secret123
User:        rahim@jogajog.local / secret123
User 2:      mita@jogajog.local / secret123
Pending user: sabbir@jogajog.local / secret123
Security:    guard@jogajog.local / secret123
Security 2:  guard.babu@jogajog.local / secret123
Pending security: guard.salma@jogajog.local / secret123
```

Seeded QR activation test serial:

```text
JQ-NEW-00001
```

Health check:

```sh
curl http://127.0.0.1:8000/health
```

This is still an MVP backend, but the main demo flows are database-backed. Database models, Alembic migrations, JWT authentication, role checks, user/profile, shop/cart/order, QR, visitor, notifications, banners, coupons, settings, and reports summary APIs are implemented. OTP, file uploads, payment gateway callbacks, push notification delivery, and advanced reporting are not implemented yet.

## Implemented API Surface

The backend now connects to local PostgreSQL and includes database-backed MVP endpoints for:

- Auth register/login with JWT
- Users/profile/status management
- Product categories and products
- Cart
- Orders
- QR code creation, activation, scan logging, and analytics
- Visitor logs and checkout
- Notifications
- Admin dashboard summary
- Coupons
- Banners
- Reports summary
- Settings placeholder
- Payment initiation placeholder

Run migrations manually:

```sh
./scripts/ensure_local_db.sh
.venv/bin/alembic upgrade head
```

Local database URL:

```text
postgresql+psycopg://jogajog:jogajog@localhost:5432/jogajog
```
