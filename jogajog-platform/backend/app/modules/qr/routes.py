from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, Request, status
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import get_current_user, require_admin
from app.shared.models import QRCode, QRScanLog, User
from app.shared.schemas import QRActivateRequest, QRCreate, QRRead, QRScanCreate, QRUpdate

router = APIRouter()


@router.get("", response_model=list[QRRead])
def list_qr_codes(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> list[QRCode]:
    stmt = select(QRCode).order_by(QRCode.id.desc())
    if current_user.role not in {"ADMIN", "SUPER_ADMIN"}:
        stmt = stmt.where(QRCode.assigned_user_id == current_user.id)
    return list(db.scalars(stmt).all())


@router.post("", response_model=QRRead, status_code=status.HTTP_201_CREATED)
def create_qr_code(payload: QRCreate, current_user: User = Depends(require_admin), db: Session = Depends(get_db)) -> QRCode:
    existing = db.scalar(select(QRCode).where(QRCode.qr_serial == payload.qr_serial))
    if existing:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="QR serial already exists")
    qr_code = QRCode(**payload.model_dump(), created_by=current_user.id)
    db.add(qr_code)
    db.commit()
    db.refresh(qr_code)
    return qr_code


@router.patch("/{qr_id}", response_model=QRRead)
def update_qr_code(
    qr_id: int,
    payload: QRUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> QRCode:
    qr_code = db.get(QRCode, qr_id)
    if qr_code is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="QR code not found")
    if current_user.role not in {"ADMIN", "SUPER_ADMIN"} and qr_code.assigned_user_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Not allowed")
    updates = payload.model_dump(exclude_none=True)
    if "title" in updates:
        qr_code.title = updates["title"]
    if "target_type" in updates:
        qr_code.target_type = updates["target_type"]
    if "target_value" in updates:
        qr_code.target_value = updates["target_value"]
    if "activation_status" in updates and current_user.role in {"ADMIN", "SUPER_ADMIN"}:
        qr_code.activation_status = updates["activation_status"]
    db.commit()
    db.refresh(qr_code)
    return qr_code


@router.post("/activate", response_model=QRRead)
def activate_qr(payload: QRActivateRequest, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> QRCode:
    qr_code = db.scalar(select(QRCode).where(QRCode.qr_serial == payload.qr_serial))
    if qr_code is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="QR code not found")
    if qr_code.assigned_user_id not in {None, current_user.id} and current_user.role not in {"ADMIN", "SUPER_ADMIN"}:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="QR code is assigned to another user")
    if qr_code.activation_status == "DISABLED":
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="QR code is disabled")
    qr_code.assigned_user_id = current_user.id if qr_code.assigned_user_id is None else qr_code.assigned_user_id
    qr_code.activation_status = "ACTIVE"
    qr_code.activated_at = datetime.now(timezone.utc)
    db.commit()
    db.refresh(qr_code)
    return qr_code


@router.post("/scan")
def record_scan(payload: QRScanCreate, request: Request, db: Session = Depends(get_db)) -> dict:
    qr_code = db.scalar(select(QRCode).where(QRCode.qr_serial == payload.qr_serial))
    if qr_code is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="QR code not found")
    scan = QRScanLog(
        qr_code_id=qr_code.id,
        ip_address=request.client.host if request.client else None,
        device_info=payload.device_info,
        approximate_location=payload.approximate_location,
        scan_source=payload.scan_source,
    )
    db.add(scan)
    db.commit()
    return {"success": True, "message": "Scan recorded", "qr_serial": qr_code.qr_serial}


@router.get("/{qr_id}/analytics")
def qr_analytics(qr_id: int, current_user: User = Depends(get_current_user), db: Session = Depends(get_db)) -> dict:
    qr_code = db.get(QRCode, qr_id)
    if qr_code is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="QR code not found")
    if current_user.role not in {"ADMIN", "SUPER_ADMIN"} and qr_code.assigned_user_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Not allowed")
    total_scans = db.scalar(select(func.count(QRScanLog.id)).where(QRScanLog.qr_code_id == qr_id))
    last_scan = db.scalar(select(func.max(QRScanLog.scanned_at)).where(QRScanLog.qr_code_id == qr_id))
    return {"qr_id": qr_id, "total_scans": total_scans or 0, "last_scan": last_scan}
