# BoostScore – Credit Score Dashboard

A Flutter fintech application featuring a pixel-accurate credit score dashboard rebuild and a secure OTP-based authentication flow.

## 📸 Screenshots

| Login Screen | OTP Input | Dashboard |
|---|---|---|
| Email/phone input with dark theme | 6-digit OTP verification | Credit score gauge + factor cards |

## 🚀 Setup

```bash
# Prerequisites: Flutter 3.x installed
git clone <repo-url>
cd boostscore
flutter pub get
flutter run
```

> **Note**: On Windows, enable Developer Mode for symlink support: `start ms-settings:developers`

## 🏗 Architecture

```
lib/
├── main.dart                  # App entry + AuthGate
├── core/
│   ├── theme/
│   │   ├── app_colors.dart    # Color palette
│   │   └── app_theme.dart     # Dark theme, spacing, typography
│   └── widgets/
│       ├── app_button.dart    # Animated button with loading state
│       ├── app_card.dart      # Consistent card styling
│       ├── app_text_field.dart # Themed text input
│       ├── loading_shimmer.dart    # Shimmer skeleton
│       ├── error_state_widget.dart # Error + retry CTA
│       └── empty_state_widget.dart # No-data state
├── data/
│   ├── models/
│   │   ├── auth_models.dart          # OTP/Token models
│   │   ├── credit_score_model.dart   # Score data model
│   │   └── credit_factor_model.dart  # Factor data model
│   └── services/
│       ├── mock_api_service.dart      # Simulated API endpoints
│       └── secure_storage_service.dart # flutter_secure_storage wrapper
├── auth/
│   ├── providers/
│   │   └── auth_provider.dart  # Riverpod auth state management
│   └── screens/
│       └── login_screen.dart   # Login + OTP UI
└── ui/
    └── dashboard/
        ├── providers/
        │   └── dashboard_provider.dart # Dashboard state management
        ├── screens/
        │   └── dashboard_screen.dart   # Main dashboard
        └── widgets/
            ├── credit_score_gauge.dart     # CustomPainter gauge
            ├── credit_factor_card.dart     # Factor cards
            ├── top_action_bar.dart         # Top action bar
            └── detailed_insights_button.dart # Bottom CTA
```

## 📦 Packages

| Package | Version | Reasoning |
|---|---|---|
| `flutter_riverpod` | ^2.6.1 | State management — clean, testable, doesn't require BuildContext |
| `flutter_secure_storage` | ^9.2.4 | Secure token storage using platform Keychain/Keystore |
| `shimmer` | ^3.0.0 | Loading skeleton animations |
| `google_fonts` | ^6.2.1 | Inter font for modern typography |

## 🔐 Auth Flow

1. **Launch** → `AuthGate` checks for stored token
2. **No token** → `LoginScreen` (email/phone input)
3. **Send OTP** → Mock API simulates `POST /auth/send-otp`
4. **Verify OTP** → `POST /auth/verify-otp` with code `123456` → returns JWT
5. **Token stored** → `flutter_secure_storage` (Keychain on iOS, Keystore on Android)
6. **Dashboard** → `GET /dashboard` with `Authorization: Bearer <token>`
7. **401 response** → auto-logout, clear token, redirect to login
8. **Logout** → clears all secure storage + cached state

## 🎨 UI States

- **Loading**: Shimmer skeleton matching dashboard layout
- **Loaded**: Animated fade-in with credit gauge, factor cards
- **Error**: Error icon + message + retry button
- **Empty**: No-data illustration with message

## ⚖️ Tradeoffs & Design Decisions

1. **Mock API over HTTP**: Used in-memory mock service instead of a local server for simplicity. The `MockApiService` class can be swapped for a real HTTP client with zero changes to the UI/provider layer.

2. **Riverpod `StateNotifier`**: Chose StateNotifier over newer Riverpod 2.0 code-gen approach for explicit state management and easier debugging.

3. **CustomPainter for gauge**: Built the credit score gauge as a `CustomPainter` rather than using a third-party chart library — this gives exact control over the tick marks, gradient, and needle animation to match the screenshot precisely.

4. **Single mock token**: The mock API validates against a single hardcoded token. In production, this would be replaced with JWT validation via a backend.

5. **Responsive via LayoutBuilder**: Used `LayoutBuilder` + `MediaQuery` for responsive design rather than a responsive framework to keep dependencies minimal.

6. **OTP hint**: Included a visible "Hint: Use OTP 123456" on the login screen for easy testing/evaluation.
