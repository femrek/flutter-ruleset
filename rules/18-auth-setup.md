---
trigger: model_decision
description: "When working with authentication, JWT tokens, token refresh, route guards, or login state"
---
> **Suggested Antigravity activation:** Model Decision — `when working with authentication, JWT tokens, token refresh, route guards, or login state`. Set this in the Customizations panel for this rule file.

---

## 18. Classic JWT Authentication Setup

This project uses **classic JWT authentication** (access + refresh tokens issued directly by the backend API). The architecture follows Clean Architecture: Domain UseCases orchestrate authentication, Repositories call auth endpoints via `dart_network_layer` / `dio` and persist tokens in `flutter_secure_storage`, and `fresh_dio` handles automatic Bearer token injection and 401 refresh.

---

### 1. Architectural Overview

```text
┌──────────────────────────────────────────────────────────┐
│ UI Layer                                                 │
│  - LoginPage / LoginView (lib/ui/features/login/)        │
│  - LoginCubit (lib/ui/core/bloc/login/)                  │
│  - AppRoot (lib/ui/app_root.dart)                        │
└───────────────▲──────────────────────────────────────────┘
                │ uses
┌───────────────┴──────────────────────────────────────────┐
│ Domain Layer                                             │
│  - AuthRepository (lib/domain/repositories/)             │
│  - Use Cases (lib/domain/use_cases/auth/):               │
│      • CheckLocalAuthStatusUseCase                       │
│      • CheckAuthSessionStatusUseCase                     │
│      • LoginUseCase                                      │
│      • LogoutUseCase                                     │
│      • WatchAuthStateUseCase                             │
└───────────────▲──────────────────────────────────────────┘
                │ implemented by / used by
┌───────────────┴──────────────────────────────────────────┐
│ Data & Networking Layer                                  │
│  - AuthRepositoryImpl (lib/data/repositories/)           │
│  - SessionRefresher (lib/data/repositories/)             │
│  - SecureTokenStorage (lib/data/repositories/)           │
│  - NetworkModule (Dio + Fresh<JwtToken> interceptor)     │
│  - AuthModule (FlutterSecureStorage)                     │
└──────────────────────────────────────────────────────────┘
```

---

### 2. Domain Contracts & Use Cases

#### 2.1 Repository Contract (`lib/domain/repositories/auth_repository.dart`)

```dart
abstract class AuthRepository {
  Future<Either<Failure, void>> login({
    required String email,
    required String password,
  });
  Future<Either<Failure, void>> logout();
  Future<bool> get isLocallyAuthenticated;
  Future<bool> get isSessionAuthenticated;
  Future<Either<Failure, void>> refreshSession();
  Stream<bool> get authStateChanges;
}
```

#### 2.2 Dual-Tier Authentication Check

1. **Local Authentication (`isLocallyAuthenticated`)**:
   - Fast, offline-friendly check verifying whether a stored token exists in `FlutterSecureStorage`.
   - **Used by `AuthGuard`** for instant route decisions without blocking navigation on network calls.
2. **Session Authentication (`isSessionAuthenticated`)**:
   - Inspects the JWT `exp` claim; if expired, proactively calls `refreshSession()` using the stored refresh token.
   - **Used on app startup** by `LoginCubit.checkAuthStatus()`.

#### 2.3 Domain Use Cases (`lib/domain/use_cases/auth/`)

Every auth interaction goes through a dedicated `@injectable` UseCase:
- `CheckLocalAuthStatusUseCase` → used by `AuthGuard`.
- `CheckAuthSessionStatusUseCase` → used by `LoginCubit` at startup.
- `LoginUseCase` → used by `LoginCubit`.
- `LogoutUseCase` → used by `LoginCubit`.
- `WatchAuthStateUseCase` → subscribes to `authStateChanges` so `LoginCubit` reacts immediately if tokens are revoked.

---

### 3. Data Layer Architecture

#### 3.1 Token Storage (`lib/data/repositories/secure_token_storage.dart`)

- Implements `fresh_dio`'s `TokenStorage<JwtToken>` backed by `FlutterSecureStorage`.
- Annotated with `@lazySingleton`.
- Persists `access_token` and `refresh_token` via `read()`, `write()`, and `delete()`.

#### 3.2 Session Refresher (`lib/data/repositories/session_refresher.dart`)

- Annotated with `@lazySingleton`.
- Uses a **separate, unauthenticated `Dio` instance** (without the `Fresh` interceptor, to avoid refresh recursion) to call `POST /auth/refresh` with the stored `refresh_token`.
- Persists and returns the new `JwtToken(accessToken: ..., refreshToken: ...)`.
- **Error Discrimination (Revocation vs. Transient)**:
  - On permanent rejection (e.g. HTTP 401/403 from `/auth/refresh`), throw `AuthRevokedFailure`.
  - On transient network errors (offline/timeout), throw `NetworkFailure` — do **not** clear stored tokens.

#### 3.3 Auth Repository Implementation (`lib/data/repositories/auth_repository_impl.dart`)

- Annotated with `@LazySingleton(as: AuthRepository)` with `LoggerMixin<AuthRepositoryImpl>`.
- **Reactive Auth State (`authStateChanges`)**: maps `_fresh.authenticationStatus` to `Stream<bool>`.
- **Login Flow**: sends `LoginCommand(email: ..., password: ...)` via `DioNetworkInvoker`, stores the returned access/refresh tokens via `_fresh.setToken(...)`, and returns `Right(null)` or `Left(Failure)`.
- **Logout Flow**: optionally calls `LogoutCommand` on the backend, then clears tokens via `_fresh.clearToken()`.
- **Refresh Flow**: calls `_sessionRefresher.refresh()` and updates `_fresh.setToken(newToken)`.

---

### 4. Network Interceptor (`lib/di/modules/network_module.dart`)

`fresh_dio` injects the `Authorization: Bearer <token>` header and intercepts HTTP 401 responses:

```dart
@module
abstract class NetworkModule with LoggerMixin<NetworkModule> {
  @lazySingleton
  Fresh<JwtToken> fresh(
    SecureTokenStorage tokenStorage,
    SessionRefresher sessionRefresher,
  ) {
    return Fresh<JwtToken>(
      tokenHeader: (token) => {'Authorization': 'Bearer ${token.accessToken}'},
      tokenStorage: tokenStorage,
      refreshToken: (token, client) async {
        log.info('Network request returned 401. Attempting token refresh...');
        try {
          return await sessionRefresher.refresh();
        } on AuthRevokedFailure catch (e, s) {
          log.severe('Refresh token rejected; revoking session', e, s);
          throw RevokeTokenException();
        } on Object catch (e, s) {
          log.warning('Transient error during token refresh', e, s);
          rethrow;
        }
      },
    );
  }
}
```

> Throw `RevokeTokenException()` **only** when the server permanently rejects the refresh token. For offline/timeout errors, rethrow so a transient glitch does not log the user out.

---

### 5. Route Guarding & Global Auth State

- **`AuthGuard`** (`lib/routing/guards/auth_guard.dart`, `@singleton`): injects `CheckLocalAuthStatusUseCase` (never a Repository or `SecureTokenStorage`). Redirects unauthenticated users to `LoginRoute` (see `07-navigation-routing.md`).
- **`LoginCubit`** (`lib/ui/core/bloc/login/login_cubit.dart`, `@lazySingleton`):
  - Freezed states: `initial()`, `loading()`, `authenticated()`, `failure(Failure failure)`.
  - Provided at `AppRoot`, calls `checkAuthStatus()` on startup, and listens to `WatchAuthStateUseCase` to transition back to `initial()` when a session is revoked.
- **`LoginPage` / `LoginView`** (`lib/ui/features/login/view/`):
  - `LoginPage` (`@RoutePage()`) resolves `LoginCubit` or renders `LoginView`.
  - `LoginView` uses `BlocConsumer<LoginCubit, LoginState>` to navigate on `authenticated` and display errors via `failure.toUiMessage()`.
