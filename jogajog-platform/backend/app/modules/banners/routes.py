from fastapi import APIRouter

from app.shared.responses import ok

router = APIRouter()


@router.get("")
def banners_placeholder() -> dict:
    return ok("Banner list placeholder", [])
