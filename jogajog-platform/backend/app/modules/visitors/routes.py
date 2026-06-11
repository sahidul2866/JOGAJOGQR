from fastapi import APIRouter

from app.shared.responses import ok

router = APIRouter()


@router.get("")
def visitor_logs_placeholder() -> dict:
    return ok("Visitor logs placeholder", [{"visitor_name": "Rahim Uddin", "status": "INSIDE"}])


@router.post("")
def create_visitor_placeholder() -> dict:
    return ok("Visitor entry placeholder")
