from fastapi import APIRouter

from app.shared.responses import ok

router = APIRouter()


@router.get("")
def settings_placeholder() -> dict:
    return ok("Settings placeholder", {"company_name": "Jogajog"})
