from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import get_current_user, hash_password, require_admin
from app.shared.models import User
from app.shared.schemas import UserCreate, UserRead, UserStatusUpdate, UserUpdate

router = APIRouter()


@router.get("/me", response_model=UserRead)
def get_profile(current_user: User = Depends(get_current_user)) -> User:
    return current_user


@router.patch("/me", response_model=UserRead)
def update_profile(
    payload: UserUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> User:
    if payload.email and payload.email != current_user.email:
        existing = db.scalar(select(User).where(User.email == payload.email))
        if existing:
            raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="Email already exists")
        current_user.email = payload.email
    if payload.phone and payload.phone != current_user.phone:
        existing = db.scalar(select(User).where(User.phone == payload.phone))
        if existing:
            raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="Phone already exists")
        current_user.phone = payload.phone
    if payload.full_name:
        current_user.full_name = payload.full_name
    db.commit()
    db.refresh(current_user)
    return current_user


@router.get("", response_model=list[UserRead])
def list_users(db: Session = Depends(get_db), _: User = Depends(require_admin)) -> list[User]:
    return list(db.scalars(select(User).order_by(User.id.desc())).all())


@router.post("", response_model=UserRead)
def create_user(
    payload: UserCreate,
    db: Session = Depends(get_db),
    _: User = Depends(require_admin),
) -> User:
    existing_email = db.scalar(select(User).where(User.email == payload.email))
    existing_phone = db.scalar(select(User).where(User.phone == payload.phone))
    if existing_email or existing_phone:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="Email or phone already exists")
    role = payload.role if payload.role in {"REGISTERED_USER", "SECURITY_STAFF", "ADMIN", "SUPER_ADMIN"} else "REGISTERED_USER"
    user = User(
        full_name=payload.full_name,
        email=payload.email,
        phone=payload.phone,
        password_hash=hash_password(payload.password),
        role=role,
        status="ACTIVE",
        is_phone_verified=True,
        is_email_verified=True,
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return user


@router.patch("/{user_id}/status", response_model=UserRead)
def update_user_status(
    user_id: int,
    payload: UserStatusUpdate,
    db: Session = Depends(get_db),
    _: User = Depends(require_admin),
) -> User:
    user = db.get(User, user_id)
    if user is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="User not found")
    if payload.status not in {"ACTIVE", "PENDING", "DISABLED"}:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Invalid status")
    user.status = payload.status
    if payload.is_phone_verified is not None:
        user.is_phone_verified = payload.is_phone_verified
    if payload.is_email_verified is not None:
        user.is_email_verified = payload.is_email_verified
    db.commit()
    db.refresh(user)
    return user
