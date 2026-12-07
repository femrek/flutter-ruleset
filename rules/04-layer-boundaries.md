---
trigger: glob
globs: "lib/**"
---
> **Suggested Antigravity activation:** Glob — `lib/**`. Set this in the Customizations panel for this rule file.

---

## 4. Strict Layer Boundaries & Architectural Rules

### 🛑 Golden Rule 1: Clean Dependency Direction
Dependencies MUST ONLY flow downwards:
`UI Layer` ➔ `Domain Layer` ⬅️ `Data Layer`, with `core/` importable by all three (and importing nothing itself).

* **UI Layer (`lib/ui`)** talks to **Domain (`Use Cases` / `Domain Models`)** and emits BLoC/Cubit states. UI NEVER imports `dio`, `dart_network_layer_core`, API DTOs, or Data Repository Implementations directly.
* **Domain Layer (`lib/domain`)** is **PURE DART**. It MUST NOT import Flutter UI widgets, `dio`, `dart_network_layer_core`/`dart_network_layer_dio`, `flutter_secure_storage`, or any third-party framework code. It may import `lib/core` and `fpdart`.
* **Data Layer (`lib/data`)** implements Domain Repository Interfaces. It owns `RequestCommand`s and DTOs, consumes `dart_network_layer_dio` and `dio`, maps `NetworkResult<T>` + DTOs to Domain Models or `Failure`s, and handles caching.
* **Routing (`lib/routing`)** depends only on **Domain** UseCases/interfaces (e.g. `CheckLocalAuthStatusUseCase`), never on concrete Data-layer classes. See `07-navigation-routing.md`.
