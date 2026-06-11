from fastapi import APIRouter

from app.shared.responses import ok

router = APIRouter()


@router.get("/summary")
def report_summary_placeholder() -> dict:
    return ok("Report summary placeholder", {"qr_scans": 8904, "orders": 342, "visitors": 1120})
