from fastapi import APIRouter, Depends

from app.core.security import require_admin
from app.shared.models import User
from app.shared.schemas import SettingsUpdate

router = APIRouter()

APP_SETTINGS = {
    "company_name": "Jogajog",
    "support_phone": "+8801000000000",
    "support_email": "support@jogajog.example",
    "payment_gateways": ["SSLCommerz", "bKash", "Nagad"],
    "storage": "local",
}


@router.get("")
def settings() -> dict:
    return APP_SETTINGS


@router.patch("")
def update_settings(payload: SettingsUpdate, _: User = Depends(require_admin)) -> dict:
    for key, value in payload.model_dump(exclude_none=True).items():
        APP_SETTINGS[key] = value
    return APP_SETTINGS
