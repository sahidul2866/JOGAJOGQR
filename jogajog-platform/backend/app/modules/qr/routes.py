from fastapi import APIRouter

from app.shared.responses import ok

router = APIRouter()


@router.get("")
def qr_codes_placeholder() -> dict:
    return ok("QR code list placeholder", [{"qr_serial": "JQ-CAR-00091", "status": "ACTIVE"}])


@router.post("/activate")
def activate_qr_placeholder() -> dict:
    return ok("QR activation placeholder")
