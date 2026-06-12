from decimal import Decimal
from uuid import uuid4

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from app.core.database import get_db
from app.core.security import get_current_user, require_admin
from app.shared.models import CartItem, Order, OrderItem, User
from app.shared.schemas import ORDER_STATUSES, OrderCreate, OrderRead

router = APIRouter()


@router.get("", response_model=list[OrderRead])
def list_orders(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> list[Order]:
    stmt = select(Order).options(selectinload(Order.items)).order_by(Order.id.desc())
    if current_user.role not in {"ADMIN", "SUPER_ADMIN"}:
        stmt = stmt.where(Order.user_id == current_user.id)
    return list(db.scalars(stmt).all())


@router.post("", response_model=OrderRead, status_code=status.HTTP_201_CREATED)
def create_order(payload: OrderCreate, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> Order:
    cart_items = list(
        db.scalars(
            select(CartItem)
            .options(selectinload(CartItem.product))
            .where(CartItem.user_id == current_user.id)
        ).all()
    )
    if not cart_items:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Cart is empty")

    subtotal = sum((item.product.discount_price or item.product.price) * item.quantity for item in cart_items)
    total = Decimal(subtotal) - payload.discount_amount + payload.delivery_charge
    order = Order(
        order_number=f"JJ-{uuid4().hex[:8].upper()}",
        user_id=current_user.id,
        subtotal=subtotal,
        discount_amount=payload.discount_amount,
        delivery_charge=payload.delivery_charge,
        total_amount=total,
        delivery_address=payload.delivery_address,
    )
    db.add(order)
    db.flush()
    for item in cart_items:
        unit_price = item.product.discount_price or item.product.price
        db.add(
            OrderItem(
                order_id=order.id,
                product_id=item.product_id,
                product_name=item.product.name,
                unit_price=unit_price,
                quantity=item.quantity,
                total_price=unit_price * item.quantity,
            )
        )
        db.delete(item)
    db.commit()
    db.refresh(order)
    return order


@router.patch("/{order_id}/status", response_model=OrderRead)
def update_order_status(order_id: int, order_status: str, db: Session = Depends(get_db), _: User = Depends(require_admin)) -> Order:
    order_status = order_status.upper()
    if order_status not in ORDER_STATUSES:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=f"Order status must be one of {sorted(ORDER_STATUSES)}")
    order = db.get(Order, order_id)
    if order is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Order not found")
    order.order_status = order_status
    db.commit()
    db.refresh(order)
    return order
