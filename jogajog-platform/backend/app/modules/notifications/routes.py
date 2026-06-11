from fastapi import APIRouter

from app.shared.responses import ok

router = APIRouter()


@router.get("")
def notifications_placeholder() -> dict:
    return ok("Notification list placeholder", [])
