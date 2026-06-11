from pathlib import Path

from app.core.config import settings


def upload_path(*parts: str) -> Path:
    path = Path(settings.upload_dir).joinpath(*parts)
    path.parent.mkdir(parents=True, exist_ok=True)
    return path
