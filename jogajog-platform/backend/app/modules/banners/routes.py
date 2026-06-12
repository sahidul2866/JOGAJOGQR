from fastapi import APIRouter, Depends, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import require_admin
from app.shared.models import Banner, User
from app.shared.schemas import BannerCreate

router = APIRouter()


@router.get("")
def list_banners(db: Session = Depends(get_db)) -> list[dict]:
    banners = db.scalars(select(Banner).order_by(Banner.display_order, Banner.id.desc())).all()
    return [
        {
            "id": banner.id,
            "title": banner.title,
            "image_path": banner.image_path,
            "link_type": banner.link_type,
            "link_value": banner.link_value,
            "display_order": banner.display_order,
            "status": banner.status,
        }
        for banner in banners
    ]


@router.post("", status_code=status.HTTP_201_CREATED)
def create_banner(payload: BannerCreate, db: Session = Depends(get_db), _: User = Depends(require_admin)) -> dict:
    banner = Banner(**payload.model_dump())
    db.add(banner)
    db.commit()
    db.refresh(banner)
    return {"id": banner.id, "title": banner.title, "status": banner.status}
