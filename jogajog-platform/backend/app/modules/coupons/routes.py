from fastapi import APIRouter

from app.shared.responses import ok

router = APIRouter()


@router.get("")
def coupons_placeholder() -> dict:
    return ok("Coupon list placeholder", [])
