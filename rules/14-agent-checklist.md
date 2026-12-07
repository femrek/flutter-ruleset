---
trigger: model_decision
description: "When adding a new feature or API endpoint end-to-end"
---
> **Suggested Antigravity activation:** Model Decision — `when adding a new feature or API endpoint end-to-end`. Set this in the Customizations panel for this rule file.

---

## 13. Agent Instructions Checklist (Before Generating Code)

When instructed to add a new feature or endpoint, follow these exact steps:

- [ ] **1. Network Command & DTO**: Create the `RequestCommand<T>` in `lib/data/network/commands/` and any API `Schema` DTOs in `lib/data/network/dtos/`.
- [ ] **2. Domain**: Create abstract repository contract in `lib/domain/repositories/` and domain models in `lib/domain/models/` (Freezed, pure Dart).
- [ ] **3. Data**: Implement the repository in `lib/data/repositories/`, executing the `RequestCommand` via `DioNetworkInvoker`. Pattern-match `NetworkResult<T>`, map success to `Right(DomainModel)`, map failure to `Left(Failure)`. Add a Local Entity only if offline persistence is required (`11-model-mapping-error-handling.md`).
- [ ] **4. DI**: Add `@LazySingleton(as: Repository)` annotation so `injectable` registers it.
- [ ] **5. Domain (Use Case)**: Create a `@injectable` UseCase class in `lib/domain/use_cases/` wrapping the repository call (always required between Cubits and Repositories).
- [ ] **6. Presentation (Cubit/BLoC)**: Create Cubit/BLoC in `lib/ui/features/<feature>/viewmodel/`, injecting the UseCase. Error states carry a `Failure`.
- [ ] **7. Presentation (UI)**: Split the screen into `<feature>_page.dart` (thin `@RoutePage()` DI wrapper, resolves the Cubit via `GetIt` in `BlocProvider(create: ...)`, no layout) and `<feature>_view.dart` (the actual UI, GetIt-free) per `10-widget-composition.md`. All strings via `slang`. Follow widget-composition rules: small `const` `StatelessWidget`s, `BlocBuilder`/`BlocSelector` for state, no hardcoded copy/colors.
- [ ] **8. Mandatory Logging**: Ensure `flutter_remote_logging` (`LoggerMixin` / `LoggerMixinConst`) is attached to all newly created or modified Repositories, Use Cases, Cubits/BLoCs, and Services. Add structured logs for invocations, data summaries, state changes, and caught exceptions (`log.warning` / `log.severe` with `e, s`). Never omit logging or use `print()`. **DO NOT** add logging directly to UI widgets (Pages, Views, or `build()` methods) to avoid log spam from frequent rebuilds; instead, log UI interactions from the Cubit/BLoC.
- [ ] **9. Route**: Add the page to `lib/routing/app_router.dart` (guard with `AuthGuard` if needed) and run `build_runner`.
- [ ] **10. Tests**: Add unit tests for the UseCase and Repository, a `bloc_test` for the Cubit/BLoC, and a `testWidgets` test for any non-trivial extracted widget (`12-testing-naming-style-ci.md`).
- [ ] **11. Run Code Gen**: Execute `dart run build_runner build --delete-conflicting-outputs`.
- [ ] **12. Linting & Formatting**: Execute `dart format lib/ test/` and `dart fix --apply lib/ test/` after feature completion, and ensure `dart analyze .` reports no issues.
- [ ] **13. Boundary check**: Run `scripts/check_layer_boundaries.sh` (or equivalent lint) before considering the feature done.
- [ ] **14. SOLID/DRY self-check**: Re-read `01-principles-solid-dry.md` and `13-must-not-do.md` — does anything here duplicate existing logic, mix responsibilities, omit logging, or depend on a concrete type instead of an interface?


