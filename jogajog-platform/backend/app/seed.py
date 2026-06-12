from decimal import Decimal
from typing import Optional

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import SessionLocal
from app.core.security import hash_password
from app.shared.models import (
    Banner,
    CartItem,
    Coupon,
    Notification,
    Order,
    OrderItem,
    Product,
    ProductCategory,
    QRCode,
    QRScanLog,
    User,
    VisitorLog,
)

DEFAULT_PASSWORD = "secret123"


def get_or_create_user(
    db: Session,
    *,
    email: str,
    phone: str,
    full_name: str,
    role: str,
    status: str = "ACTIVE",
    password: str = DEFAULT_PASSWORD,
    verified: bool = True,
    profile_image_path: Optional[str] = None,
) -> User:
    user = db.scalar(select(User).where(User.email == email))
    if user is None:
        user = User(
            full_name=full_name,
            email=email,
            phone=phone,
            password_hash=hash_password(password),
            role=role,
        )
        db.add(user)
        db.flush()
    user.full_name = full_name
    user.phone = phone
    user.role = role
    user.status = status
    user.is_phone_verified = verified
    user.is_email_verified = verified
    user.profile_image_path = profile_image_path
    return user


def get_or_create_category(
    db: Session, *, name: str, slug: str, status: str = "ACTIVE"
) -> ProductCategory:
    category = db.scalar(select(ProductCategory).where(ProductCategory.slug == slug))
    if category is None:
        category = ProductCategory(name=name, slug=slug)
        db.add(category)
        db.flush()
    category.name = name
    category.status = status
    return category


def get_or_create_product(
    db: Session,
    *,
    name: str,
    slug: str,
    category_id: int,
    price: Decimal,
    discount_price: Optional[Decimal],
    stock_quantity: int,
    short_description: str,
    status: str = "ACTIVE",
    image_path: Optional[str] = None,
) -> Product:
    product = db.scalar(select(Product).where(Product.slug == slug))
    if product is None:
        product = Product(
            name=name,
            slug=slug,
            category_id=category_id,
            price=price,
            discount_price=discount_price,
            stock_quantity=stock_quantity,
            short_description=short_description,
            description=short_description,
            status=status,
            image_path=image_path,
        )
        db.add(product)
        db.flush()
    product.category_id = category_id
    product.price = price
    product.discount_price = discount_price
    product.stock_quantity = stock_quantity
    product.short_description = short_description
    product.description = short_description
    product.status = status
    product.image_path = image_path
    return product


def upsert_cart_item(db: Session, *, user_id: int, product_id: int, quantity: int) -> None:
    item = db.scalar(
        select(CartItem).where(
            CartItem.user_id == user_id, CartItem.product_id == product_id
        )
    )
    if item is None:
        item = CartItem(user_id=user_id, product_id=product_id)
        db.add(item)
    item.quantity = quantity


def upsert_qr(
    db: Session,
    *,
    serial: str,
    qr_type: str,
    title: str,
    target_type: str,
    target_value: str,
    activation_status: str,
    created_by: int,
    assigned_user_id: Optional[int] = None,
    linked_product_id: Optional[int] = None,
    scan_count: int = 0,
) -> QRCode:
    qr = db.scalar(select(QRCode).where(QRCode.qr_serial == serial))
    if qr is None:
        qr = QRCode(
            qr_serial=serial,
            qr_type=qr_type,
            title=title,
            target_type=target_type,
            target_value=target_value,
            activation_status=activation_status,
            created_by=created_by,
            assigned_user_id=assigned_user_id,
            linked_product_id=linked_product_id,
        )
        db.add(qr)
    qr.qr_type = qr_type
    qr.title = title
    qr.target_type = target_type
    qr.target_value = target_value
    qr.activation_status = activation_status
    qr.created_by = created_by
    qr.assigned_user_id = assigned_user_id
    qr.linked_product_id = linked_product_id
    db.flush()

    existing_scans = db.scalars(
        select(QRScanLog).where(QRScanLog.qr_code_id == qr.id)
    ).all()
    for _ in range(max(0, scan_count - len(existing_scans))):
        db.add(
            QRScanLog(
                qr_code_id=qr.id,
                device_info="Demo mobile browser",
                approximate_location="Dhaka",
                scan_source="APP",
            )
        )
    return qr


def upsert_notification(
    db: Session,
    *,
    title: str,
    message: str,
    notification_type: str,
    user_id: Optional[int] = None,
    is_read: bool = False,
) -> None:
    notification = db.scalar(
        select(Notification).where(
            Notification.title == title, Notification.user_id == user_id
        )
    )
    if notification is None:
        notification = Notification(title=title, user_id=user_id)
        db.add(notification)
    notification.message = message
    notification.notification_type = notification_type
    notification.is_read = is_read


def upsert_visitor(
    db: Session,
    *,
    visitor_name: str,
    visitor_phone: str,
    visitor_address: str,
    vehicle_registration_number: Optional[str],
    destination_type: str,
    destination_details: str,
    visiting_person: str,
    entry_status: str,
    created_by_security_staff_id: int,
    notes: str,
) -> None:
    visitor = db.scalar(
        select(VisitorLog).where(VisitorLog.visitor_phone == visitor_phone)
    )
    if visitor is None:
        visitor = VisitorLog(visitor_name=visitor_name, visitor_phone=visitor_phone)
        db.add(visitor)
    visitor.visitor_name = visitor_name
    visitor.visitor_address = visitor_address
    visitor.vehicle_registration_number = vehicle_registration_number
    visitor.destination_type = destination_type
    visitor.destination_details = destination_details
    visitor.visiting_person = visiting_person
    visitor.entry_status = entry_status
    visitor.created_by_security_staff_id = created_by_security_staff_id
    visitor.notes = notes


def upsert_coupon(
    db: Session,
    *,
    code: str,
    discount_type: str,
    discount_value: Decimal,
    minimum_order_amount: Decimal,
    max_discount_amount: Optional[Decimal],
    usage_limit: Optional[int],
    status: str,
) -> None:
    coupon = db.scalar(select(Coupon).where(Coupon.code == code))
    if coupon is None:
        coupon = Coupon(code=code)
        db.add(coupon)
    coupon.discount_type = discount_type
    coupon.discount_value = discount_value
    coupon.minimum_order_amount = minimum_order_amount
    coupon.max_discount_amount = max_discount_amount
    coupon.usage_limit = usage_limit
    coupon.status = status


def upsert_banner(
    db: Session,
    *,
    title: str,
    image_path: str,
    link_type: str,
    link_value: str,
    display_order: int,
    status: str,
) -> None:
    banner = db.scalar(select(Banner).where(Banner.title == title))
    if banner is None:
        banner = Banner(title=title)
        db.add(banner)
    banner.image_path = image_path
    banner.link_type = link_type
    banner.link_value = link_value
    banner.display_order = display_order
    banner.status = status


def create_order_if_missing(
    db: Session,
    *,
    order_number: str,
    user_id: int,
    items: list[tuple[Product, int]],
    delivery_address: str,
    discount_amount: Decimal,
    delivery_charge: Decimal,
    order_status: str,
    payment_status: str,
    tracking_number: Optional[str],
) -> None:
    order = db.scalar(select(Order).where(Order.order_number == order_number))
    if order is not None:
        order.order_status = order_status
        order.payment_status = payment_status
        order.tracking_number = tracking_number
        return

    subtotal = sum((product.discount_price or product.price) * quantity for product, quantity in items)
    total = subtotal - discount_amount + delivery_charge
    order = Order(
        order_number=order_number,
        user_id=user_id,
        subtotal=subtotal,
        discount_amount=discount_amount,
        delivery_charge=delivery_charge,
        total_amount=total,
        payment_status=payment_status,
        order_status=order_status,
        delivery_address=delivery_address,
        tracking_number=tracking_number,
    )
    db.add(order)
    db.flush()
    for product, quantity in items:
        unit_price = product.discount_price or product.price
        db.add(
            OrderItem(
                order_id=order.id,
                product_id=product.id,
                product_name=product.name,
                unit_price=unit_price,
                quantity=quantity,
                total_price=unit_price * quantity,
            )
        )


def seed() -> None:
    db = SessionLocal()
    try:
        super_admin = get_or_create_user(
            db,
            email="superadmin@jogajog.local",
            phone="01700000000",
            full_name="Jogajog Super Admin",
            role="SUPER_ADMIN",
        )
        admin = get_or_create_user(
            db,
            email="admin@jogajog.local",
            phone="01700000001",
            full_name="Nusrat Admin",
            role="ADMIN",
        )
        ops_admin = get_or_create_user(
            db,
            email="ops.admin@jogajog.local",
            phone="01700000004",
            full_name="Tanvir Operations Admin",
            role="ADMIN",
        )
        guard_amin = get_or_create_user(
            db,
            email="guard@jogajog.local",
            phone="01700000003",
            full_name="Guard Amin",
            role="SECURITY_STAFF",
        )
        guard_babu = get_or_create_user(
            db,
            email="guard.babu@jogajog.local",
            phone="01700000005",
            full_name="Guard Babu",
            role="SECURITY_STAFF",
        )
        guard_salma = get_or_create_user(
            db,
            email="guard.salma@jogajog.local",
            phone="01700000006",
            full_name="Salma Security",
            role="SECURITY_STAFF",
            status="PENDING",
            verified=False,
        )
        rahim = get_or_create_user(
            db,
            email="rahim@jogajog.local",
            phone="01700000002",
            full_name="Rahim Uddin",
            role="REGISTERED_USER",
        )
        mita = get_or_create_user(
            db,
            email="mita@jogajog.local",
            phone="01700000007",
            full_name="Mita Akter",
            role="REGISTERED_USER",
        )
        sabbir = get_or_create_user(
            db,
            email="sabbir@jogajog.local",
            phone="01700000008",
            full_name="Sabbir Hossain",
            role="REGISTERED_USER",
            status="PENDING",
            verified=False,
        )
        disabled_user = get_or_create_user(
            db,
            email="disabled.user@jogajog.local",
            phone="01700000009",
            full_name="Disabled Demo User",
            role="REGISTERED_USER",
            status="DISABLED",
        )

        car = get_or_create_category(db, name="Car QR", slug="car-qr")
        house = get_or_create_category(db, name="House QR", slug="house-qr")
        lost_found = get_or_create_category(db, name="Lost and Found QR", slug="lost-and-found-qr")
        emergency = get_or_create_category(db, name="Emergency Contact QR", slug="emergency-contact-qr")
        accessories = get_or_create_category(db, name="Accessories", slug="accessories")

        products = {
            "car_tag": get_or_create_product(
                db,
                name="Car QR eTag",
                slug="car-qr-etag",
                category_id=car.id,
                price=Decimal("1200.00"),
                discount_price=Decimal("999.00"),
                stock_quantity=120,
                short_description="Vehicle owner contact QR product for emergency communication.",
                image_path="/uploads/products/car-qr-etag.png",
            ),
            "premium_car": get_or_create_product(
                db,
                name="Premium Windshield QR",
                slug="premium-windshield-qr",
                category_id=car.id,
                price=Decimal("1800.00"),
                discount_price=Decimal("1499.00"),
                stock_quantity=45,
                short_description="Weatherproof premium QR for car windshield and parking alerts.",
                image_path="/uploads/products/premium-windshield-qr.png",
            ),
            "house_ring": get_or_create_product(
                db,
                name="House Ring QR",
                slug="house-ring-qr",
                category_id=house.id,
                price=Decimal("1500.00"),
                discount_price=None,
                stock_quantity=80,
                short_description="House emergency QR profile for visitor and emergency contact.",
                image_path="/uploads/products/house-ring-qr.png",
            ),
            "lost_sticker": get_or_create_product(
                db,
                name="Lost & Found QR Sticker",
                slug="lost-found-qr-sticker",
                category_id=lost_found.id,
                price=Decimal("350.00"),
                discount_price=Decimal("299.00"),
                stock_quantity=250,
                short_description="QR sticker for bags, keys, wallets, and personal items.",
                image_path="/uploads/products/lost-found-sticker.png",
            ),
            "emergency_card": get_or_create_product(
                db,
                name="Emergency Contact QR Card",
                slug="emergency-contact-qr-card",
                category_id=emergency.id,
                price=Decimal("650.00"),
                discount_price=Decimal("599.00"),
                stock_quantity=140,
                short_description="Wallet card with emergency contact QR and medical note profile.",
                image_path="/uploads/products/emergency-contact-card.png",
            ),
            "keyring": get_or_create_product(
                db,
                name="QR Keyring Holder",
                slug="qr-keyring-holder",
                category_id=accessories.id,
                price=Decimal("220.00"),
                discount_price=None,
                stock_quantity=300,
                short_description="Accessory holder for lost-and-found QR tags.",
                image_path="/uploads/products/qr-keyring-holder.png",
            ),
            "inactive_plate": get_or_create_product(
                db,
                name="Legacy Bike Plate QR",
                slug="legacy-bike-plate-qr",
                category_id=car.id,
                price=Decimal("500.00"),
                discount_price=None,
                stock_quantity=0,
                short_description="Inactive legacy bike plate QR demo product.",
                status="INACTIVE",
                image_path="/uploads/products/legacy-bike-plate-qr.png",
            ),
        }

        upsert_cart_item(db, user_id=rahim.id, product_id=products["car_tag"].id, quantity=1)
        upsert_cart_item(db, user_id=rahim.id, product_id=products["lost_sticker"].id, quantity=2)
        upsert_cart_item(db, user_id=mita.id, product_id=products["house_ring"].id, quantity=1)

        create_order_if_missing(
            db,
            order_number="JJ-10024",
            user_id=rahim.id,
            items=[(products["car_tag"], 1), (products["lost_sticker"], 1)],
            delivery_address="House 12, Road 3, Dhanmondi, Dhaka",
            discount_amount=Decimal("100.00"),
            delivery_charge=Decimal("80.00"),
            order_status="PROCESSING",
            payment_status="PAID",
            tracking_number="TRK-10024",
        )
        create_order_if_missing(
            db,
            order_number="JJ-10025",
            user_id=rahim.id,
            items=[(products["emergency_card"], 1)],
            delivery_address="Flat A-5, Green Tower, Mirpur, Dhaka",
            discount_amount=Decimal("0.00"),
            delivery_charge=Decimal("80.00"),
            order_status="SHIPPED",
            payment_status="PAID",
            tracking_number="TRK-10025",
        )
        create_order_if_missing(
            db,
            order_number="JJ-10026",
            user_id=mita.id,
            items=[(products["house_ring"], 1), (products["keyring"], 2)],
            delivery_address="Office 301, Motijheel, Dhaka",
            discount_amount=Decimal("150.00"),
            delivery_charge=Decimal("80.00"),
            order_status="DELIVERED",
            payment_status="PAID",
            tracking_number="TRK-10026",
        )
        create_order_if_missing(
            db,
            order_number="JJ-10027",
            user_id=sabbir.id,
            items=[(products["premium_car"], 1)],
            delivery_address="Nasirabad, Chattogram",
            discount_amount=Decimal("0.00"),
            delivery_charge=Decimal("120.00"),
            order_status="PENDING",
            payment_status="UNPAID",
            tracking_number=None,
        )
        create_order_if_missing(
            db,
            order_number="JJ-10028",
            user_id=disabled_user.id,
            items=[(products["lost_sticker"], 3)],
            delivery_address="Uttara, Dhaka",
            discount_amount=Decimal("0.00"),
            delivery_charge=Decimal("80.00"),
            order_status="CANCELLED",
            payment_status="FAILED",
            tracking_number=None,
        )

        upsert_qr(
            db,
            serial="JQ-CAR-SEED-001",
            qr_type="VEHICLE_OWNER_CONTACT",
            assigned_user_id=rahim.id,
            linked_product_id=products["car_tag"].id,
            title="Rahim Car QR",
            target_type="PHONE_CALL",
            target_value=rahim.phone,
            activation_status="ACTIVE",
            created_by=super_admin.id,
            scan_count=7,
        )
        upsert_qr(
            db,
            serial="JQ-HOME-SEED-002",
            qr_type="HOME_EMERGENCY",
            assigned_user_id=mita.id,
            linked_product_id=products["house_ring"].id,
            title="Mita Home QR",
            target_type="WHATSAPP",
            target_value=mita.phone,
            activation_status="ACTIVE",
            created_by=admin.id,
            scan_count=3,
        )
        upsert_qr(
            db,
            serial="JQ-LOST-SEED-003",
            qr_type="LOST_AND_FOUND",
            assigned_user_id=rahim.id,
            linked_product_id=products["lost_sticker"].id,
            title="Rahim Bag QR",
            target_type="MESSAGE",
            target_value="Please call if found",
            activation_status="ACTIVE",
            created_by=admin.id,
            scan_count=12,
        )
        upsert_qr(
            db,
            serial="JQ-NEW-00001",
            qr_type="USER_ACTIVATION",
            assigned_user_id=None,
            linked_product_id=products["emergency_card"].id,
            title="New Activatable QR",
            target_type="PHONE_CALL",
            target_value=rahim.phone,
            activation_status="INACTIVE",
            created_by=super_admin.id,
        )

        upsert_visitor(
            db,
            visitor_name="Mita Akter",
            visitor_phone="01800000001",
            visitor_address="Mirpur, Dhaka",
            vehicle_registration_number="DHAKA-METRO-GA-12-3456",
            destination_type="Flat",
            destination_details="A-5",
            visiting_person="Rahim Uddin",
            entry_status="CHECKED_IN",
            created_by_security_staff_id=guard_amin.id,
            notes="Seed checked-in visitor entry.",
        )
        upsert_visitor(
            db,
            visitor_name="Sabbir Hossain",
            visitor_phone="01800000002",
            visitor_address="Badda, Dhaka",
            vehicle_registration_number="DHAKA-METRO-CHA-22-1122",
            destination_type="Office",
            destination_details="Office 301",
            visiting_person="Accounts team",
            entry_status="CHECKED_OUT",
            created_by_security_staff_id=guard_babu.id,
            notes="Seed checked-out visitor entry.",
        )
        upsert_visitor(
            db,
            visitor_name="Ayesha Khan",
            visitor_phone="01800000003",
            visitor_address="Uttara, Dhaka",
            vehicle_registration_number=None,
            destination_type="Flat",
            destination_details="B-2",
            visiting_person="Nabila Rahman",
            entry_status="PENDING",
            created_by_security_staff_id=guard_amin.id,
            notes="Waiting for host confirmation.",
        )

        upsert_notification(
            db,
            user_id=rahim.id,
            title="Welcome to Jogajog",
            message="Your QR dashboard is ready.",
            notification_type="GENERAL",
            is_read=True,
        )
        upsert_notification(
            db,
            user_id=rahim.id,
            title="QR scanned",
            message="Rahim Car QR was scanned from Dhaka.",
            notification_type="QR_SCAN",
        )
        upsert_notification(
            db,
            user_id=mita.id,
            title="Order delivered",
            message="Order JJ-10026 was delivered successfully.",
            notification_type="ORDER",
            is_read=True,
        )
        upsert_notification(
            db,
            user_id=None,
            title="Launch offer",
            message="Use code JOGAJOG10 on selected QR products.",
            notification_type="PROMO",
        )
        upsert_notification(
            db,
            user_id=None,
            title="Security announcement",
            message="Visitor checkout must be completed before shift handover.",
            notification_type="SECURITY",
        )

        upsert_coupon(
            db,
            code="JOGAJOG10",
            discount_type="PERCENT",
            discount_value=Decimal("10.00"),
            minimum_order_amount=Decimal("500.00"),
            max_discount_amount=Decimal("150.00"),
            usage_limit=500,
            status="ACTIVE",
        )
        upsert_coupon(
            db,
            code="WELCOME50",
            discount_type="FIXED",
            discount_value=Decimal("50.00"),
            minimum_order_amount=Decimal("300.00"),
            max_discount_amount=None,
            usage_limit=300,
            status="ACTIVE",
        )
        upsert_coupon(
            db,
            code="EXPIRED20",
            discount_type="PERCENT",
            discount_value=Decimal("20.00"),
            minimum_order_amount=Decimal("500.00"),
            max_discount_amount=Decimal("100.00"),
            usage_limit=0,
            status="INACTIVE",
        )

        upsert_banner(
            db,
            title="Bangladesh Launch Offer",
            image_path="/uploads/banners/launch-offer.png",
            link_type="PRODUCT_LIST",
            link_value="/products",
            display_order=1,
            status="ACTIVE",
        )
        upsert_banner(
            db,
            title="Vehicle Safety Week",
            image_path="/uploads/banners/vehicle-safety-week.png",
            link_type="CATEGORY",
            link_value="car-qr",
            display_order=2,
            status="ACTIVE",
        )

        db.commit()
        print("Seed data ready.")
        print("Super admin: superadmin@jogajog.local / secret123")
        print("Admin:       admin@jogajog.local / secret123")
        print("Admin 2:     ops.admin@jogajog.local / secret123")
        print("User:        rahim@jogajog.local / secret123")
        print("User 2:      mita@jogajog.local / secret123")
        print("Security:    guard@jogajog.local / secret123")
        print("Security 2:  guard.babu@jogajog.local / secret123")
        print("Activatable QR serial: JQ-NEW-00001")
    finally:
        db.close()


if __name__ == "__main__":
    seed()
