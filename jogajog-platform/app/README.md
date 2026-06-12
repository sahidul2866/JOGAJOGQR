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

## UI Theme

The app uses a Bangladesh flag-inspired brand system:

- Primary green: `#006A4E`
- Dark green: `#004D39`
- Red accent: `#F42A41`
- Soft green and neutral backgrounds for readable production screens
- Red is reserved for small accents, alerts, and important states

Theme, typography, spacing, radii, inputs, buttons, cards, badges, and table styling are centralized under `lib/core/theme/`.

Mock data is separated under `lib/shared/mock/` so the next phase can replace it with API-backed repositories without rewriting UI widgets.
