from fastapi import APIRouter

from app.shared.responses import ok

router = APIRouter()


@router.get("")
def list_products_placeholder() -> dict:
    return ok("Product list placeholder", [{"name": "Car QR eTag", "price": 1200}])
