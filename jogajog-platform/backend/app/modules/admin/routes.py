from fastapi import APIRouter

from app.shared.responses import ok

router = APIRouter()


@router.get("/dashboard")
def dashboard_placeholder() -> dict:
    return ok(
        "Admin dashboard placeholder",
        {
            "total_users": 1248,
            "total_orders": 342,
            "active_qr_codes": 924,
            "today_visitor_logs": 41,
        },
    )
