from datetime import datetime
from typing import Optional

from sqlalchemy import Boolean, DateTime, ForeignKey, Integer, Numeric, String, Text, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


class TimestampMixin:
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now())


class User(Base, TimestampMixin):
    __tablename__ = "users"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    full_name: Mapped[str] = mapped_column(String(150))
    email: Mapped[str] = mapped_column(String(150), unique=True, index=True)
    phone: Mapped[str] = mapped_column(String(40), unique=True, index=True)
    password_hash: Mapped[str] = mapped_column(String(255))
    role: Mapped[str] = mapped_column(String(40), default="REGISTERED_USER", index=True)
    profile_image_path: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    status: Mapped[str] = mapped_column(String(30), default="ACTIVE", index=True)
    is_phone_verified: Mapped[bool] = mapped_column(Boolean, default=False)
    is_email_verified: Mapped[bool] = mapped_column(Boolean, default=False)


class ProductCategory(Base, TimestampMixin):
    __tablename__ = "product_categories"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    name: Mapped[str] = mapped_column(String(120), unique=True)
    slug: Mapped[str] = mapped_column(String(140), unique=True, index=True)
    status: Mapped[str] = mapped_column(String(30), default="ACTIVE")

    products = relationship("Product", back_populates="category")


class Product(Base, TimestampMixin):
    __tablename__ = "products"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    name: Mapped[str] = mapped_column(String(180), index=True)
    slug: Mapped[str] = mapped_column(String(200), unique=True, index=True)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    short_description: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    price: Mapped[Numeric] = mapped_column(Numeric(12, 2))
    discount_price: Mapped[Optional[Numeric]] = mapped_column(Numeric(12, 2), nullable=True)
    category_id: Mapped[Optional[int]] = mapped_column(ForeignKey("product_categories.id"), nullable=True)
    image_path: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    stock_quantity: Mapped[int] = mapped_column(Integer, default=0)
    status: Mapped[str] = mapped_column(String(30), default="ACTIVE")

    category = relationship("ProductCategory", back_populates="products")


class CartItem(Base, TimestampMixin):
    __tablename__ = "cart_items"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    product_id: Mapped[int] = mapped_column(ForeignKey("products.id"))
    quantity: Mapped[int] = mapped_column(Integer, default=1)

    product = relationship("Product")


class Order(Base, TimestampMixin):
    __tablename__ = "orders"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    order_number: Mapped[str] = mapped_column(String(40), unique=True, index=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    subtotal: Mapped[Numeric] = mapped_column(Numeric(12, 2), default=0)
    discount_amount: Mapped[Numeric] = mapped_column(Numeric(12, 2), default=0)
    delivery_charge: Mapped[Numeric] = mapped_column(Numeric(12, 2), default=0)
    total_amount: Mapped[Numeric] = mapped_column(Numeric(12, 2), default=0)
    payment_status: Mapped[str] = mapped_column(String(30), default="UNPAID")
    order_status: Mapped[str] = mapped_column(String(30), default="PROCESSING")
    delivery_address: Mapped[str] = mapped_column(Text)
    tracking_number: Mapped[Optional[str]] = mapped_column(String(80), nullable=True)

    items = relationship("OrderItem", cascade="all, delete-orphan", back_populates="order")


class OrderItem(Base):
    __tablename__ = "order_items"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    order_id: Mapped[int] = mapped_column(ForeignKey("orders.id"), index=True)
    product_id: Mapped[int] = mapped_column(ForeignKey("products.id"))
    product_name: Mapped[str] = mapped_column(String(180))
    unit_price: Mapped[Numeric] = mapped_column(Numeric(12, 2))
    quantity: Mapped[int] = mapped_column(Integer)
    total_price: Mapped[Numeric] = mapped_column(Numeric(12, 2))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())

    order = relationship("Order", back_populates="items")


class QRCode(Base, TimestampMixin):
    __tablename__ = "qr_codes"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    qr_serial: Mapped[str] = mapped_column(String(80), unique=True, index=True)
    qr_type: Mapped[str] = mapped_column(String(60))
    assigned_user_id: Mapped[Optional[int]] = mapped_column(ForeignKey("users.id"), nullable=True, index=True)
    linked_product_id: Mapped[Optional[int]] = mapped_column(ForeignKey("products.id"), nullable=True)
    title: Mapped[str] = mapped_column(String(180))
    target_type: Mapped[str] = mapped_column(String(60))
    target_value: Mapped[str] = mapped_column(String(255))
    qr_image_path: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    activation_status: Mapped[str] = mapped_column(String(30), default="INACTIVE")
    activated_at: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    created_by: Mapped[Optional[int]] = mapped_column(ForeignKey("users.id"), nullable=True)


class QRScanLog(Base):
    __tablename__ = "qr_scan_logs"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    qr_code_id: Mapped[int] = mapped_column(ForeignKey("qr_codes.id"), index=True)
    scanned_by_user_id: Mapped[Optional[int]] = mapped_column(ForeignKey("users.id"), nullable=True)
    scanned_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    ip_address: Mapped[Optional[str]] = mapped_column(String(80), nullable=True)
    device_info: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    approximate_location: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    scan_source: Mapped[Optional[str]] = mapped_column(String(80), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())


class VisitorLog(Base, TimestampMixin):
    __tablename__ = "visitor_logs"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    visitor_name: Mapped[str] = mapped_column(String(150), index=True)
    visitor_age: Mapped[Optional[int]] = mapped_column(Integer, nullable=True)
    visitor_address: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    visitor_phone: Mapped[str] = mapped_column(String(40), index=True)
    vehicle_registration_number: Mapped[Optional[str]] = mapped_column(String(80), nullable=True)
    visitor_photo_path: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    vehicle_photo_path: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    destination_type: Mapped[str] = mapped_column(String(80))
    destination_details: Mapped[str] = mapped_column(String(255))
    visiting_person: Mapped[Optional[str]] = mapped_column(String(150), nullable=True)
    time_in: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    time_out: Mapped[Optional[datetime]] = mapped_column(DateTime(timezone=True), nullable=True)
    entry_status: Mapped[str] = mapped_column(String(30), default="CHECKED_IN", index=True)
    created_by_security_staff_id: Mapped[Optional[int]] = mapped_column(ForeignKey("users.id"), nullable=True)
    notes: Mapped[Optional[str]] = mapped_column(Text, nullable=True)


class Notification(Base):
    __tablename__ = "notifications"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    user_id: Mapped[Optional[int]] = mapped_column(ForeignKey("users.id"), nullable=True, index=True)
    title: Mapped[str] = mapped_column(String(180))
    message: Mapped[str] = mapped_column(Text)
    notification_type: Mapped[str] = mapped_column(String(60), default="GENERAL")
    is_read: Mapped[bool] = mapped_column(Boolean, default=False)
    related_entity_type: Mapped[Optional[str]] = mapped_column(String(80), nullable=True)
    related_entity_id: Mapped[Optional[int]] = mapped_column(Integer, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())


class Coupon(Base, TimestampMixin):
    __tablename__ = "coupons"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    code: Mapped[str] = mapped_column(String(60), unique=True, index=True)
    discount_type: Mapped[str] = mapped_column(String(30))
    discount_value: Mapped[Numeric] = mapped_column(Numeric(12, 2))
    minimum_order_amount: Mapped[Numeric] = mapped_column(Numeric(12, 2), default=0)
    max_discount_amount: Mapped[Optional[Numeric]] = mapped_column(Numeric(12, 2), nullable=True)
    usage_limit: Mapped[Optional[int]] = mapped_column(Integer, nullable=True)
    used_count: Mapped[int] = mapped_column(Integer, default=0)
    status: Mapped[str] = mapped_column(String(30), default="ACTIVE")


class Banner(Base, TimestampMixin):
    __tablename__ = "banners"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    title: Mapped[str] = mapped_column(String(180))
    image_path: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    link_type: Mapped[Optional[str]] = mapped_column(String(60), nullable=True)
    link_value: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    display_order: Mapped[int] = mapped_column(Integer, default=0)
    status: Mapped[str] = mapped_column(String(30), default="ACTIVE")
