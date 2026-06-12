from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from app.core.database import get_db
from app.core.security import get_current_user
from app.shared.models import CartItem, Product, User
from app.shared.schemas import CartItemCreate, CartItemRead, CartItemUpdate

router = APIRouter()


@router.get("", response_model=list[CartItemRead])
def get_cart(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> list[CartItem]:
    stmt = select(CartItem).options(selectinload(CartItem.product)).where(CartItem.user_id == current_user.id)
    return list(db.scalars(stmt).all())


@router.post("", response_model=CartItemRead, status_code=status.HTTP_201_CREATED)
def add_to_cart(payload: CartItemCreate, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> CartItem:
    product = db.get(Product, payload.product_id)
    if product is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Product not found")
    item = db.scalar(select(CartItem).where(CartItem.user_id == current_user.id, CartItem.product_id == payload.product_id))
    if item:
        item.quantity += payload.quantity
    else:
        item = CartItem(user_id=current_user.id, product_id=payload.product_id, quantity=payload.quantity)
        db.add(item)
    db.commit()
    db.refresh(item)
    return item


@router.patch("/{item_id}", response_model=CartItemRead)
def update_cart_item(item_id: int, payload: CartItemUpdate, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> CartItem:
    item = db.get(CartItem, item_id)
    if item is None or item.user_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Cart item not found")
    item.quantity = payload.quantity
    db.commit()
    db.refresh(item)
    return item


@router.delete("/{item_id}", status_code=status.HTTP_204_NO_CONTENT)
def remove_cart_item(item_id: int, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> None:
    item = db.get(CartItem, item_id)
    if item is None or item.user_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Cart item not found")
    db.delete(item)
    db.commit()
