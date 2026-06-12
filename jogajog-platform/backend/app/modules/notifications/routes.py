from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import or_, select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import get_current_user, require_admin
from app.shared.models import Notification, User
from app.shared.schemas import NotificationCreate, NotificationRead

router = APIRouter()


@router.get("", response_model=list[NotificationRead])
def list_notifications(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> list[Notification]:
    stmt = select(Notification).where(or_(Notification.user_id == current_user.id, Notification.user_id.is_(None))).order_by(Notification.id.desc())
    return list(db.scalars(stmt).all())


@router.post("", response_model=NotificationRead, status_code=status.HTTP_201_CREATED)
def create_notification(payload: NotificationCreate, db: Session = Depends(get_db), _: User = Depends(require_admin)) -> Notification:
    notification = Notification(**payload.model_dump())
    db.add(notification)
    db.commit()
    db.refresh(notification)
    return notification


@router.patch("/read-all")
def mark_all_as_read(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> dict:
    notifications = db.scalars(
        select(Notification).where(or_(Notification.user_id == current_user.id, Notification.user_id.is_(None)))
    ).all()
    for notification in notifications:
        notification.is_read = True
    db.commit()
    return {"success": True, "updated": len(notifications)}


@router.patch("/{notification_id}/read", response_model=NotificationRead)
def mark_as_read(notification_id: int, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> Notification:
    notification = db.get(Notification, notification_id)
    if notification is None or notification.user_id not in {None, current_user.id}:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Notification not found")
    notification.is_read = True
    db.commit()
    db.refresh(notification)
    return notification
