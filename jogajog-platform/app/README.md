# Jogajog App

Single Flutter application for the Jogajog platform.

This app intentionally contains all role experiences in one Flutter app:

- Public user
- Registered user
- Security staff
- Admin
- Super admin

Admin screens are not a separate Flutter app. They are presented through role-based navigation and should later be protected by backend JWT claims and RBAC checks.

## Run

```sh
flutter pub get
flutter run
```

For web:

```sh
flutter run -d chrome
```

Current implementation is UI skeleton and mock data only. Backend API integration, real authentication, database persistence, payment gateway integration, push notifications, and camera integrations are future steps.
