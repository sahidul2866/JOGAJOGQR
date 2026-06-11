from fastapi import APIRouter

from app.shared.responses import ok

router = APIRouter()


@router.get("")
def cart_placeholder() -> dict:
    return ok("Cart placeholder", {"items": [], "total": 0})
