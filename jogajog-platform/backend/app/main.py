from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.core.config import settings
from app.modules.admin.routes import router as admin_router
from app.modules.banners.routes import router as banner_router
from app.modules.auth.routes import router as auth_router
from app.modules.cart.routes import router as cart_router
from app.modules.coupons.routes import router as coupon_router
from app.modules.notifications.routes import router as notification_router
from app.modules.orders.routes import router as order_router
from app.modules.payments.routes import router as payment_router
from app.modules.products.routes import router as product_router
from app.modules.qr.routes import router as qr_router
from app.modules.reports.routes import router as report_router
from app.modules.settings.routes import router as setting_router
from app.modules.users.routes import router as user_router
from app.modules.visitors.routes import router as visitor_router

app = FastAPI(title=settings.app_name)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health", tags=["health"])
def health_check() -> dict[str, str]:
    return {"status": "ok", "app": settings.app_name}


app.include_router(auth_router, prefix="/api/v1/auth", tags=["auth"])
app.include_router(user_router, prefix="/api/v1/users", tags=["users"])
app.include_router(product_router, prefix="/api/v1/products", tags=["products"])
app.include_router(cart_router, prefix="/api/v1/cart", tags=["cart"])
app.include_router(order_router, prefix="/api/v1/orders", tags=["orders"])
app.include_router(qr_router, prefix="/api/v1/qr", tags=["qr"])
app.include_router(notification_router, prefix="/api/v1/notifications", tags=["notifications"])
app.include_router(visitor_router, prefix="/api/v1/visitors", tags=["visitors"])
app.include_router(admin_router, prefix="/api/v1/admin", tags=["admin"])
app.include_router(payment_router, prefix="/api/v1/payments", tags=["payments"])
app.include_router(coupon_router, prefix="/api/v1/coupons", tags=["coupons"])
app.include_router(banner_router, prefix="/api/v1/banners", tags=["banners"])
app.include_router(report_router, prefix="/api/v1/reports", tags=["reports"])
app.include_router(setting_router, prefix="/api/v1/settings", tags=["settings"])
