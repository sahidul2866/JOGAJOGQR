from fastapi import APIRouter

from app.core.security import create_access_token
from app.shared.responses import ok

router = APIRouter()


@router.post("/login")
def login_placeholder() -> dict:
    token = create_access_token("mock-user-id", {"role": "REGISTERED_USER"})
    return ok("Mock login token created", {"access_token": token, "token_type": "bearer"})


@router.post("/register")
def register_placeholder() -> dict:
    return ok("Registration endpoint placeholder")
