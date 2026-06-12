from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import require_security_or_admin
from app.shared.models import Notification, User, VisitorLog
from app.shared.schemas import VisitorCreate, VisitorRead

router = APIRouter()


@router.get("", response_model=list[VisitorRead])
def list_visitor_logs(db: Session = Depends(get_db), _: User = Depends(require_security_or_admin)) -> list[VisitorLog]:
    return list(db.scalars(select(VisitorLog).order_by(VisitorLog.id.desc())).all())


@router.post("", response_model=VisitorRead, status_code=status.HTTP_201_CREATED)
def create_visitor(payload: VisitorCreate, current_user: User = Depends(require_security_or_admin), db: Session = Depends(get_db)) -> VisitorLog:
    active_duplicate = db.scalar(
        select(VisitorLog).where(
            VisitorLog.visitor_phone == payload.visitor_phone,
            VisitorLog.entry_status.in_(["PENDING", "CHECKED_IN"]),
        )
    )
    if active_duplicate:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="Visitor already has an open entry")
    visitor = VisitorLog(**payload.model_dump(), created_by_security_staff_id=current_user.id)
    db.add(visitor)
    db.commit()
    db.refresh(visitor)
    return visitor


@router.get("/{visitor_id}", response_model=VisitorRead)
def get_visitor(visitor_id: int, db: Session = Depends(get_db), _: User = Depends(require_security_or_admin)) -> VisitorLog:
    visitor = db.get(VisitorLog, visitor_id)
    if visitor is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Visitor log not found")
    return visitor


@router.patch("/{visitor_id}/checkout", response_model=VisitorRead)
def checkout_visitor(visitor_id: int, db: Session = Depends(get_db), _: User = Depends(require_security_or_admin)) -> VisitorLog:
    visitor = db.get(VisitorLog, visitor_id)
    if visitor is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Visitor log not found")
    if visitor.entry_status == "CHECKED_OUT":
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Visitor is already checked out")
    visitor.time_out = datetime.now(timezone.utc)
    visitor.entry_status = "CHECKED_OUT"
    db.commit()
    db.refresh(visitor)
    return visitor


@router.post("/emergency-alert")
def emergency_alert(
    message: str,
    current_user: User = Depends(require_security_or_admin),
    db: Session = Depends(get_db),
) -> dict:
    notification = Notification(
        user_id=None,
        title="Emergency visitor alert",
        message=message,
        notification_type="EMERGENCY",
        related_entity_type="VISITOR",
    )
    db.add(notification)
    db.commit()
    return {"success": True, "message": "Emergency alert recorded"}
