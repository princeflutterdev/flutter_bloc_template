# Flutter BLoC Starter Template

A production-ready Flutter starter template using a **Feature-First MVVM + Repository** architecture with **BLoC (`flutter_bloc` v9)**, **GoRouter**, **Dio**, and **FlutterSecureStorage**.

Built and verified on **Flutter 3.50.1 / Dart 3.14.0** (with `material_ui` and strict analyzer type checks enabled).

---

## Tech Stack

| Layer | Package | Purpose |
| --- | --- | --- |
| State Management | `flutter_bloc ^9.1.3` | Predictable event/state flow with `sealed` events & states |
| Value Equality | `equatable ^2.0.7` | Concise equality for models, events, and states |
| Routing | `go_router ^17.0.0` | Declarative routing with reactive auth redirects |
| Networking | `dio ^5.8.0` | HTTP client with auth header & 401 token-clear interceptors |
| Secure Storage | `flutter_secure_storage ^10.0.0` | Encrypted persistence for auth tokens |
| UI | `material_ui` | Material 3 light & dark themes via `ColorScheme.fromSeed` |
| Testing | `bloc_test ^10.0.0` | Unit testing for BLoC state transitions |
| Linting | `flutter_lints ^6.0.0` | Recommended lints + strict casts, inference, and raw types |

---

## Project Structure

```text
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart      # API base URL (--dart-define) & timeouts
│   ├── network/
│   │   ├── api_client.dart         # Dio factory with auth & 401 interceptors
│   │   └── api_exception.dart      # Unified DioException → ApiException mapping
│   ├── router/
│   │   └── app_router.dart         # GoRouter + GoRouterRefreshStream auth guard
│   ├── storage/
│   │   └── token_storage.dart      # FlutterSecureStorage wrapper
│   └── theme/
│       └── app_theme.dart          # Material 3 light & dark ThemeData
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   └── auth_repository.dart
│   │   ├── domain/
│   │   │   └── auth_user.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   ├── auth_bloc.dart
│   │       │   ├── auth_event.dart
│   │       │   └── auth_state.dart
│   │       └── login_screen.dart
│   └── home/
│       ├── data/
│       │   └── home_repository.dart
│       ├── domain/
│       │   └── item_model.dart
│       └── presentation/
│           ├── bloc/
│           │   ├── home_bloc.dart
│           │   ├── home_event.dart
│           │   └── home_state.dart
│           └── home_screen.dart
└── main.dart
scripts/
└── create_feature.sh               # Scaffolds a new feature module
test/
└── features/
    └── auth/
        └── auth_bloc_test.dart     # AuthBloc unit tests
```

---

## Getting Started

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Run the App
The API base URL defaults to `https://jsonplaceholder.typicode.com` (used by `HomeRepository` for `/todos`) and can be overridden at build/run time using `--dart-define`:

```bash
flutter run --dart-define=API_BASE_URL=https://your-api.example.com/v1
```

### 3. Adding iOS Support (Optional)
This template was initialized with `--platforms=android,web` to avoid selecting a local Apple signing certificate automatically. To add the `ios/` folder locally:

```bash
flutter create . --platforms=ios
```

### 4. Analyze & Test
```bash
flutter analyze
flutter test
```

---

## Architecture Notes

- **Dependency Wiring (`lib/main.dart`)**: `TokenStorage`, `Dio` (`ApiClient.create`), `AuthRepository`, `HomeRepository`, and `AuthBloc` are instantiated at the app root. Repositories are exposed via `MultiRepositoryProvider`, and `AuthBloc` is shared via `BlocProvider.value` (and properly closed on dispose).
- **Auth & Reactive Routing (`lib/core/router/app_router.dart`)**: `AppRouter` listens to `AuthBloc.stream` through `GoRouterRefreshStream`:
  - `AuthInitial` / `AuthLoading` → stays on the current route (no redirect flicker).
  - `AuthUnauthenticated` / `AuthFailure` → redirects to `/login`.
  - `AuthAuthenticated` on `/login` → redirects to `/home`.
- **Network Layer (`lib/core/network/`)**:
  - `ApiClient` automatically attaches `Authorization: Bearer <token>` on outgoing requests when a token is stored, and clears the stored token on HTTP `401` responses.
  - `ApiException.fromDio` converts timeouts (including `transformTimeout`), connection errors, and HTTP error payloads (`response.data['message']`) into user-friendly errors.
- **Optimistic Updates (`lib/features/home/`)**: `HomeBloc` demonstrates loading, pull-to-refresh, and optimistic checkbox toggling with automatic rollback and an error `SnackBar` if the repository throws.

---

## Connecting Your Live API

Search for `TODO:` comments in the repositories to replace the mock implementations with real endpoints:

1. `lib/features/auth/data/auth_repository.dart`
   - `restoreSession()` → call your `/me` endpoint and parse `AuthUser.fromJson`.
   - `login()` → call your `/auth/login` endpoint, persist the returned access token with `_tokenStorage.saveToken(...)`, and return the `AuthUser`.
2. `lib/features/home/data/home_repository.dart`
   - Already wired to JSONPlaceholder (`GET /todos?_limit=20` and `PATCH /todos/:id`). Swap the paths and `ItemModel.fromJson` when connecting your own backend.

---

## Scaffolding a New Feature

Use the included generator script to create a new feature following the exact `data/domain/presentation/bloc` structure:

```bash
./scripts/create_feature.sh user_profile
```

This creates:

```text
lib/features/user_profile/
├── data/user_profile_repository.dart
├── domain/user_profile_model.dart
└── presentation/
    ├── bloc/
    │   ├── user_profile_bloc.dart
    │   ├── user_profile_event.dart
    │   └── user_profile_state.dart
    └── user_profile_screen.dart
```

Feature names must be lowercase `snake_case` (e.g., `orders`, `user_profile`). After generating a feature:
1. Register its repository in `MultiRepositoryProvider` inside `lib/main.dart`.
2. Add a `GoRoute` entry in `lib/core/router/app_router.dart`.
3. Add unit tests under `test/features/<feature_name>/`.

---

## Conventions

- All analyzer strict checks are enabled in `analysis_options.yaml` (`strict-casts`, `strict-inference`, `strict-raw-types`).
- Use `sealed` classes for BLoC events/states when representing mutually exclusive states (like `AuthState`), or a single immutable state class with a status enum and `copyWith` (like `HomeState`).
- Guard async `emit(...)` calls with `if (isClosed) return;` inside BLoC handlers.
- Keep models immutable, extending `Equatable` with `fromJson`, `toJson`, and `copyWith`.
