from fastapi import APIRouter

from app.shared.responses import ok

router = APIRouter()


@router.get("")
def orders_placeholder() -> dict:
    return ok("Order list placeholder", [{"order_number": "JJ-10024", "status": "PROCESSING"}])
