from datetime import datetime
from decimal import Decimal
from typing import List, Optional

from pydantic import BaseModel, ConfigDict, field_validator


USER_STATUSES = {"ACTIVE", "PENDING", "DISABLED"}
PRODUCT_STATUSES = {"ACTIVE", "INACTIVE", "LOW_STOCK", "PUBLISHED", "DISABLED"}
ORDER_STATUSES = {"PENDING", "CONFIRMED", "PROCESSING", "SHIPPED", "DELIVERED", "CANCELLED"}
PAYMENT_STATUSES = {"UNPAID", "PAID", "FAILED", "REFUNDED"}
QR_STATUSES = {"ACTIVE", "INACTIVE", "DISABLED"}
VISITOR_STATUSES = {"PENDING", "CHECKED_IN", "CHECKED_OUT", "CANCELLED"}
COUPON_STATUSES = {"ACTIVE", "EXPIRED", "DISABLED", "INACTIVE"}
DISCOUNT_TYPES = {"PERCENT", "FIXED"}


def require_text(value: str, field_name: str) -> str:
    if not value or not value.strip():
        raise ValueError(f"{field_name} is required")
    return value.strip()


class UserCreate(BaseModel):
    full_name: str
    email: str
    phone: str
    password: str
    role: str = "REGISTERED_USER"

    @field_validator("full_name", "email", "phone", "password")
    @classmethod
    def required_user_text(cls, value: str) -> str:
        return require_text(value, "User field")


class LoginRequest(BaseModel):
    username: str
    password: str

    @field_validator("username", "password")
    @classmethod
    def required_login_text(cls, value: str) -> str:
        return require_text(value, "Login field")


class UserRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    full_name: str
    email: str
    phone: str
    role: str
    status: str
    is_phone_verified: bool
    is_email_verified: bool


class UserUpdate(BaseModel):
    full_name: Optional[str] = None
    email: Optional[str] = None
    phone: Optional[str] = None


class UserStatusUpdate(BaseModel):
    status: str
    is_phone_verified: Optional[bool] = None
    is_email_verified: Optional[bool] = None

    @field_validator("status")
    @classmethod
    def valid_user_status(cls, value: str) -> str:
        value = require_text(value, "User status").upper()
        if value not in USER_STATUSES:
            raise ValueError(f"User status must be one of {sorted(USER_STATUSES)}")
        return value


class PasswordChangeRequest(BaseModel):
    current_password: str
    new_password: str

    @field_validator("current_password", "new_password")
    @classmethod
    def required_password_text(cls, value: str) -> str:
        return require_text(value, "Password")


class PasswordResetRequest(BaseModel):
    username: str
    new_password: str

    @field_validator("username", "new_password")
    @classmethod
    def required_reset_text(cls, value: str) -> str:
        return require_text(value, "Password reset field")


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserRead


class CategoryCreate(BaseModel):
    name: str
    slug: str
    status: str = "ACTIVE"

    @field_validator("name", "slug")
    @classmethod
    def required_category_text(cls, value: str) -> str:
        return require_text(value, "Category field")

    @field_validator("status")
    @classmethod
    def valid_category_status(cls, value: str) -> str:
        value = require_text(value, "Category status").upper()
        if value not in PRODUCT_STATUSES:
            raise ValueError(f"Category status must be one of {sorted(PRODUCT_STATUSES)}")
        return value


class CategoryRead(CategoryCreate):
    model_config = ConfigDict(from_attributes=True)
    id: int


class ProductCreate(BaseModel):
    name: str
    slug: str
    description: Optional[str] = None
    short_description: Optional[str] = None
    price: Decimal
    discount_price: Optional[Decimal] = None
    category_id: Optional[int] = None
    image_path: Optional[str] = None
    stock_quantity: int = 0
    status: str = "ACTIVE"

    @field_validator("name", "slug")
    @classmethod
    def required_product_text(cls, value: str) -> str:
        return require_text(value, "Product field")

    @field_validator("status")
    @classmethod
    def valid_product_status(cls, value: str) -> str:
        value = require_text(value, "Product status").upper()
        if value not in PRODUCT_STATUSES:
            raise ValueError(f"Product status must be one of {sorted(PRODUCT_STATUSES)}")
        return value


class ProductRead(ProductCreate):
    model_config = ConfigDict(from_attributes=True)
    id: int


class CartItemCreate(BaseModel):
    product_id: int
    quantity: int = 1

    @field_validator("quantity")
    @classmethod
    def valid_cart_quantity(cls, value: int) -> int:
        if value < 1:
            raise ValueError("Quantity must be at least 1")
        return value


class CartItemUpdate(BaseModel):
    quantity: int

    @field_validator("quantity")
    @classmethod
    def valid_update_quantity(cls, value: int) -> int:
        if value < 1:
            raise ValueError("Quantity must be at least 1")
        return value


class CartItemRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    user_id: int
    product_id: int
    quantity: int
    product: Optional[ProductRead] = None


class OrderCreate(BaseModel):
    delivery_address: str
    delivery_charge: Decimal = Decimal("80.00")
    discount_amount: Decimal = Decimal("0.00")

    @field_validator("delivery_address")
    @classmethod
    def required_delivery_address(cls, value: str) -> str:
        return require_text(value, "Delivery address")


class OrderItemRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    product_id: int
    product_name: str
    unit_price: Decimal
    quantity: int
    total_price: Decimal


class OrderRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    order_number: str
    user_id: int
    subtotal: Decimal
    discount_amount: Decimal
    delivery_charge: Decimal
    total_amount: Decimal
    payment_status: str
    order_status: str
    delivery_address: str
    tracking_number: Optional[str] = None
    items: List[OrderItemRead] = []


class QRCreate(BaseModel):
    qr_serial: str
    qr_type: str
    title: str
    target_type: str
    target_value: str
    assigned_user_id: Optional[int] = None
    linked_product_id: Optional[int] = None

    @field_validator("qr_serial", "qr_type", "title", "target_type", "target_value")
    @classmethod
    def required_qr_text(cls, value: str) -> str:
        return require_text(value, "QR field")


class QRRead(QRCreate):
    model_config = ConfigDict(from_attributes=True)
    id: int
    activation_status: str
    activated_at: Optional[datetime] = None


class QRActivateRequest(BaseModel):
    qr_serial: str

    @field_validator("qr_serial")
    @classmethod
    def required_qr_serial(cls, value: str) -> str:
        return require_text(value, "QR serial")


class QRUpdate(BaseModel):
    title: Optional[str] = None
    target_type: Optional[str] = None
    target_value: Optional[str] = None
    activation_status: Optional[str] = None

    @field_validator("activation_status")
    @classmethod
    def valid_qr_status(cls, value: Optional[str]) -> Optional[str]:
        if value is None:
            return value
        value = require_text(value, "QR status").upper()
        if value not in QR_STATUSES:
            raise ValueError(f"QR status must be one of {sorted(QR_STATUSES)}")
        return value


class QRScanCreate(BaseModel):
    qr_serial: str
    device_info: Optional[str] = None
    approximate_location: Optional[str] = None
    scan_source: Optional[str] = "APP"

    @field_validator("qr_serial")
    @classmethod
    def required_scan_serial(cls, value: str) -> str:
        return require_text(value, "QR serial")


class VisitorCreate(BaseModel):
    visitor_name: str
    visitor_age: Optional[int] = None
    visitor_address: Optional[str] = None
    visitor_phone: str
    vehicle_registration_number: Optional[str] = None
    destination_type: str
    destination_details: str
    visiting_person: Optional[str] = None
    notes: Optional[str] = None

    @field_validator("visitor_name", "visitor_phone", "destination_type", "destination_details")
    @classmethod
    def required_visitor_text(cls, value: str) -> str:
        return require_text(value, "Visitor field")


class VisitorRead(VisitorCreate):
    model_config = ConfigDict(from_attributes=True)
    id: int
    time_in: datetime
    time_out: Optional[datetime] = None
    entry_status: str


class NotificationCreate(BaseModel):
    user_id: Optional[int] = None
    title: str
    message: str
    notification_type: str = "GENERAL"

    @field_validator("title", "message")
    @classmethod
    def required_notification_text(cls, value: str) -> str:
        return require_text(value, "Notification field")


class NotificationRead(NotificationCreate):
    model_config = ConfigDict(from_attributes=True)
    id: int
    is_read: bool
    created_at: datetime


class CouponCreate(BaseModel):
    code: str
    discount_type: str
    discount_value: Decimal
    minimum_order_amount: Decimal = Decimal("0.00")
    max_discount_amount: Optional[Decimal] = None
    usage_limit: Optional[int] = None
    status: str = "ACTIVE"

    @field_validator("code")
    @classmethod
    def required_coupon_code(cls, value: str) -> str:
        return require_text(value, "Coupon code").upper()

    @field_validator("discount_type")
    @classmethod
    def valid_discount_type(cls, value: str) -> str:
        value = require_text(value, "Discount type").upper()
        if value not in DISCOUNT_TYPES:
            raise ValueError(f"Discount type must be one of {sorted(DISCOUNT_TYPES)}")
        return value

    @field_validator("status")
    @classmethod
    def valid_coupon_status(cls, value: str) -> str:
        value = require_text(value, "Coupon status").upper()
        if value not in COUPON_STATUSES:
            raise ValueError(f"Coupon status must be one of {sorted(COUPON_STATUSES)}")
        return value


class CouponApplyRequest(BaseModel):
    code: str
    subtotal: Decimal

    @field_validator("code")
    @classmethod
    def required_apply_code(cls, value: str) -> str:
        return require_text(value, "Coupon code").upper()


class BannerCreate(BaseModel):
    title: str
    image_path: Optional[str] = None
    link_type: Optional[str] = None
    link_value: Optional[str] = None
    display_order: int = 0
    status: str = "ACTIVE"

    @field_validator("title")
    @classmethod
    def required_banner_title(cls, value: str) -> str:
        return require_text(value, "Banner title")


class SettingsUpdate(BaseModel):
    company_name: Optional[str] = None
    support_phone: Optional[str] = None
    support_email: Optional[str] = None
