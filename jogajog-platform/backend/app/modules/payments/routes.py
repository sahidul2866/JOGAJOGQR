from fastapi import APIRouter

from app.shared.responses import ok

router = APIRouter()


@router.post("/initiate")
def payment_initiate_placeholder() -> dict:
    return ok("Payment gateway integration placeholder")
