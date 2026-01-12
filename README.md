# Therapist App

A production-ready Flutter mobile application for a therapy/chat platform where users can register, login, view therapists, and chat with them.

## Features

- **Authentication**: Register, Login, Logout with JWT (access + refresh tokens)
- **Dashboard**: User overview, subscription status, quick actions
- **Therapist Management**: Browse and view therapist profiles
- **Chat System**: Real-time messaging with therapists, chat history
- **Profile Management**: View and edit user profile with photo upload
- **Subscription/Payments**: Multiple subscription plans
- **Settings**: Theme (light/dark), language preferences
- **Message Limits**: Free tier message limits with subscription upsell

## Tech Stack

- **Platform**: Flutter (latest stable)
- **Architecture**: Clean Architecture / MVVM
- **State Management**: Riverpod
- **Networking**: Dio with interceptors
- **Authentication**: JWT with auto-refresh
- **Local Storage**: flutter_secure_storage for tokens
- **UI**: Material 3 Design
- **Routing**: go_router
- **Localization**: i18n ready with ARB files

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── app.dart                     # Main app widget
├── core/                        # Core functionality
│   ├── constants/               # App constants
│   ├── di/                      # Dependency injection
│   ├── error/                   # Error handling
│   ├── network/                 # Network layer
│   ├── router/                  # App routing
│   ├── storage/                 # Local storage
│   └── theme/                   # App theming
├── data/                        # Data layer
│   ├── datasources/remote/      # API data sources
│   ├── models/                  # Data models
│   └── repositories/            # Repository implementations
├── domain/                      # Domain layer
│   ├── entities/                # Business entities
│   └── repositories/            # Repository interfaces
├── l10n/                        # Localization
└── presentation/                # Presentation layer
    ├── providers/               # State management
    ├── screens/                 # UI screens
    └── widgets/                 # Reusable widgets
```

## Screens

1. **Splash Screen** - Auth check with animation
2. **Login Screen** - Email/password login
3. **Register Screen** - User registration with photo upload
4. **Dashboard Screen** - Home with quick actions
5. **Therapist List Screen** - Browse therapists
6. **Therapist Details Screen** - Full therapist profile
7. **Chat Screen** - Messaging interface
8. **Chat Sessions Screen** - Chat history
9. **Profile Screen** - View/edit profile
10. **Settings Screen** - Theme/language
11. **Payment Screen** - Subscription plans

## Getting Started

### Prerequisites

- Flutter SDK (>=3.2.0)
- Dart SDK (>=3.2.0)
- Android Studio / VS Code

### Installation

1. Install dependencies
```bash
flutter pub get
```

2. Generate localization files
```bash
flutter gen-l10n
```

3. Update API base URL in `lib/core/constants/api_constants.dart`

4. Run the app
```bash
flutter run
```

## API Endpoints

### Authentication
- `POST /api/auth/register/`
- `POST /api/auth/login/`
- `POST /api/auth/refresh/`
- `POST /api/auth/logout/`

### Profile
- `GET /api/me/`
- `PATCH /api/me/`

### Dashboard
- `GET /api/dashboard/`

### Therapists
- `GET /api/therapists/`
- `GET /api/therapists/<id>/`

### Chat
- `GET /api/chat/`
- `POST /api/chat/send/`
- `POST /api/chat/new/`
- `POST /api/chat/switch/<id>/`
- `GET|POST|DELETE /api/chat/sessions/`

### Payments
- `POST /api/payments/start/`

## Build

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```
