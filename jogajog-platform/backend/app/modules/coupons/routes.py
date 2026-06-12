from decimal import Decimal

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import require_admin
from app.shared.models import Coupon, User
from app.shared.schemas import CouponApplyRequest, CouponCreate

router = APIRouter()


@router.get("")
def list_coupons(db: Session = Depends(get_db)) -> list[dict]:
    coupons = db.scalars(select(Coupon).order_by(Coupon.id.desc())).all()
    return [
        {
            "id": coupon.id,
            "code": coupon.code,
            "discount_type": coupon.discount_type,
            "discount_value": str(coupon.discount_value),
            "status": coupon.status,
        }
        for coupon in coupons
    ]


@router.post("", status_code=status.HTTP_201_CREATED)
def create_coupon(payload: CouponCreate, db: Session = Depends(get_db), _: User = Depends(require_admin)) -> dict:
    existing = db.scalar(select(Coupon).where(Coupon.code == payload.code))
    if existing:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="Coupon code already exists")
    coupon = Coupon(**payload.model_dump())
    db.add(coupon)
    db.commit()
    db.refresh(coupon)
    return {"id": coupon.id, "code": coupon.code, "status": coupon.status}


@router.post("/apply")
def apply_coupon(payload: CouponApplyRequest, db: Session = Depends(get_db)) -> dict:
    coupon = db.scalar(select(Coupon).where(Coupon.code == payload.code.upper(), Coupon.status == "ACTIVE"))
    if coupon is None:
        return {"valid": False, "discount_amount": "0.00", "message": "Invalid coupon"}
    if payload.subtotal < coupon.minimum_order_amount:
        return {"valid": False, "discount_amount": "0.00", "message": "Minimum order amount not met"}
    if coupon.discount_type == "PERCENT":
        discount = payload.subtotal * coupon.discount_value / Decimal("100")
    else:
        discount = coupon.discount_value
    if coupon.max_discount_amount is not None:
        discount = min(discount, coupon.max_discount_amount)
    return {"valid": True, "discount_amount": str(discount), "message": "Coupon applied"}
