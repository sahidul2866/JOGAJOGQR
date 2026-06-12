from fastapi import APIRouter

router = APIRouter()


@router.post("/initiate")
def payment_initiate_placeholder() -> dict:
    return {"success": True, "message": "Payment gateway integration placeholder"}
