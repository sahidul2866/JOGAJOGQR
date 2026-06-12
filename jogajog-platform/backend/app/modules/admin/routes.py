from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import require_admin
from app.shared.models import Order, QRCode, QRScanLog, User, VisitorLog

router = APIRouter()


@router.get("/dashboard")
def dashboard(db: Session = Depends(get_db), _: User = Depends(require_admin)) -> dict:
    recent_orders = db.scalars(select(Order).order_by(Order.id.desc()).limit(5)).all()
    recent_visitors = db.scalars(select(VisitorLog).order_by(VisitorLog.id.desc()).limit(5)).all()
    recent_scans = db.execute(
        select(QRScanLog, QRCode)
        .join(QRCode, QRCode.id == QRScanLog.qr_code_id)
        .order_by(QRScanLog.id.desc())
        .limit(5)
    ).all()
    recent_users = db.scalars(select(User).order_by(User.id.desc()).limit(5)).all()
    return {
        "total_users": db.scalar(select(func.count(User.id))) or 0,
        "total_orders": db.scalar(select(func.count(Order.id))) or 0,
        "active_qr_codes": db.scalar(select(func.count(QRCode.id)).where(QRCode.activation_status == "ACTIVE")) or 0,
        "visitor_logs": db.scalar(select(func.count(VisitorLog.id))) or 0,
        "today_visitor_logs": db.scalar(select(func.count(VisitorLog.id)).where(func.date(VisitorLog.time_in) == func.current_date())) or 0,
        "pending_orders": db.scalar(select(func.count(Order.id)).where(Order.order_status.in_(["PENDING", "PROCESSING"]))) or 0,
        "monthly_qr_scans": db.scalar(select(func.count(QRScanLog.id))) or 0,
        "recent_orders": [
            {
                "order_number": order.order_number,
                "total_amount": str(order.total_amount),
                "order_status": order.order_status,
                "payment_status": order.payment_status,
                "delivery_address": order.delivery_address,
            }
            for order in recent_orders
        ],
        "recent_visitor_logs": [
            {
                "visitor_name": visitor.visitor_name,
                "destination": visitor.destination_details,
                "entry_status": visitor.entry_status,
                "time_in": visitor.time_in,
                "time_out": visitor.time_out,
            }
            for visitor in recent_visitors
        ],
        "recent_qr_activity": [
            {
                "qr_serial": qr.qr_serial,
                "title": qr.title,
                "scanned_at": scan.scanned_at,
                "location": scan.approximate_location,
                "source": scan.scan_source,
            }
            for scan, qr in recent_scans
        ],
        "recent_user_activity": [
            {
                "full_name": user.full_name,
                "email": user.email,
                "role": user.role,
                "status": user.status,
            }
            for user in recent_users
        ],
    }
