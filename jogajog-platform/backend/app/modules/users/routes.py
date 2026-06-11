from fastapi import APIRouter

from app.shared.responses import ok

router = APIRouter()


@router.get("/me")
def profile_placeholder() -> dict:
    return ok("Profile placeholder", {"full_name": "Mock User", "role": "REGISTERED_USER"})
