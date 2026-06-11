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

Health check:

```sh
curl http://127.0.0.1:8000/health
```

This is a scaffold only. Database models, Alembic migrations, real authentication, OTP, uploads, payment gateway callbacks, and notification delivery are intentionally not implemented yet.
