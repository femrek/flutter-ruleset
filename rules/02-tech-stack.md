---
trigger: model_decision
description: "When adding, changing, or choosing a package or dependency"
---
> **Suggested Antigravity activation:** Model Decision — `when adding, changing, or choosing a package/dependency`. Set this in the Customizations panel for this rule file.

---

## 2. Tech Stack & Package Responsibilities

| Package | Layer / Role | Primary Responsibility |
| :--- | :--- | :--- |
| `flutter_bloc` | **UI Layer** | BLoC / Cubit state management & UI event handling |
| `auto_route` | **Routing** | Type-safe navigation, nested routes, and route guards |
| `get_it` | **DI Layer** | Service locator container |
| `injectable` | **DI Layer** | Code-generation based dependency injection setup |
| `dio` | **Data Layer** | Low-level HTTP client |
| `fresh_dio` | **Data Layer** | Automatic JWT Bearer token injection and 401 refresh interceptor for Dio |
| `flutter_secure_storage` | **Data Layer** | Encrypted persistence for JWT access/refresh tokens (`SecureTokenStorage`) |
| `dart_network_layer_core` | **Core / Contracts** | Framework-agnostic network contracts: `INetworkInvoker`, `RequestCommand<T>`, `NetworkResult<T>` sealed result hierarchy |
| `dart_network_layer_dio` | **Data Layer** | `DioNetworkInvoker` — Dio-based implementation of `INetworkInvoker` |
| `fpdart` | **Domain / Data** | Functional error handling via `Either<Failure, T>` across Repository, UseCase, and Cubit boundaries |
| `envied` | **Config Layer** | Type-safe compile-time environment variable injection |
| `freezed` / `freezed_annotation` | **Domain / UI** | Immutable value classes (domain models, BLoC states) with union/sealed support |
| `json_annotation` | **Data Layer** | JSON serialization for API DTOs and optional local entities |
| `slang` / `slang_flutter` | **UI / Core** | Type-safe internationalization (i18n / l10n) |
| `flutter_remote_logging` | **Core / Diagnostics** | Remote and local structured logging (`LoggerMixin`, `LoggerMixinConst`) |
| `web` | **Platform / Web** | Standard W3C Web API bindings (Flutter Web support) |

> **Note on linting:** this project is initialized with `very_good_analysis` at project setup (see `analysis_options.yaml`). Agents should follow whatever rules that config enforces (e.g. it typically forbids unused imports, requires trailing commas, and disallows `print`) rather than inventing separate style rules here. Do not add a second lint package on top of it.
>
> **Do not introduce a replacement or competing package for anything in this table** (a different state manager, a different DI container, a different router, a different HTTP client, a different logging library, an `Either`/`Result` package) without asking first — this table is the single source of truth for the stack.
>
> **Logging is mandatory:** `flutter_remote_logging` is the sole logging library for the project. Agents must ALWAYS add structured logging in all components and layers using `LoggerMixin` / `LoggerMixinConst` (never raw `print` or `debugPrint`).

