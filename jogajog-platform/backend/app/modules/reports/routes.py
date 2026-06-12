from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import require_admin
from app.shared.models import Order, QRCode, QRScanLog, User, VisitorLog

router = APIRouter()


@router.get("/summary")
def report_summary(db: Session = Depends(get_db), _: User = Depends(require_admin)) -> dict:
    order_status_rows = db.execute(
        select(Order.order_status, func.count(Order.id), func.coalesce(func.sum(Order.total_amount), 0))
        .group_by(Order.order_status)
        .order_by(Order.order_status)
    ).all()
    payment_status_rows = db.execute(
        select(Order.payment_status, func.count(Order.id))
        .group_by(Order.payment_status)
        .order_by(Order.payment_status)
    ).all()
    qr_rows = db.execute(
        select(QRCode.qr_serial, QRCode.title, QRCode.activation_status, func.count(QRScanLog.id))
        .join(QRScanLog, QRScanLog.qr_code_id == QRCode.id, isouter=True)
        .group_by(QRCode.id)
        .order_by(func.count(QRScanLog.id).desc())
        .limit(10)
    ).all()
    visitor_status_rows = db.execute(
        select(VisitorLog.entry_status, func.count(VisitorLog.id))
        .group_by(VisitorLog.entry_status)
        .order_by(VisitorLog.entry_status)
    ).all()
    user_status_rows = db.execute(
        select(User.role, User.status, func.count(User.id))
        .group_by(User.role, User.status)
        .order_by(User.role, User.status)
    ).all()
    return {
        "qr_scans": db.scalar(select(func.count(QRScanLog.id))) or 0,
        "orders": db.scalar(select(func.count(Order.id))) or 0,
        "visitors": db.scalar(select(func.count(VisitorLog.id))) or 0,
        "users": db.scalar(select(func.count(User.id))) or 0,
        "revenue": str(db.scalar(select(func.coalesce(func.sum(Order.total_amount), 0))) or 0),
        "order_report": [
            {"status": status, "count": count, "revenue": str(revenue)}
            for status, count, revenue in order_status_rows
        ],
        "payment_report": [
            {"status": status, "count": count}
            for status, count in payment_status_rows
        ],
        "qr_scan_report": [
            {"serial": serial, "title": title, "status": status, "scan_count": scan_count}
            for serial, title, status, scan_count in qr_rows
        ],
        "visitor_report": [
            {"status": status, "count": count}
            for status, count in visitor_status_rows
        ],
        "user_activity_report": [
            {"role": role, "status": status, "count": count}
            for role, status, count in user_status_rows
        ],
    }
