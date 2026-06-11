from enum import StrEnum

from fastapi import HTTPException, status


class UserRole(StrEnum):
    public_user = "PUBLIC_USER"
    registered_user = "REGISTERED_USER"
    security_staff = "SECURITY_STAFF"
    admin = "ADMIN"
    super_admin = "SUPER_ADMIN"


def require_roles(current_role: UserRole, allowed_roles: set[UserRole]) -> None:
    if current_role not in allowed_roles:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Insufficient permissions")
