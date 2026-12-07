---
trigger: always_on
---
> **Suggested Antigravity activation:** Always On. Set this in the Customizations panel for this rule file.

---

## 11. What the Agent Must NOT Do

- ❌ Guess or silently work around ambiguous or conflicting requirements — if a requested change isn't clearly covered by a rule or seems to conflict with one, stop and ask the developer instead of bending a layer boundary to make it "just work."
- ❌ Introduce a replacement or second package for anything already in the stack table (`02-tech-stack.md`) — no alternative state manager, DI container, router, HTTP client, or `Either`/`Result` package — without asking first.
- ❌ Call `GetIt.I<T>()` inside a `View`, feature widget, UseCase, or Repository — constructor-inject instead. The *only* sanctioned exception is a screen's dedicated `<Feature>Page` wrapper (`10-widget-composition.md`), whose sole responsibility is resolving the BLoC/Cubit via GetIt inside `BlocProvider(create: ...)` and handing off to the `<Feature>View`. A `Page` file must never contain layout, styling, or business logic.
- ❌ Put business logic, network calls, or DB access inside a widget's `build()` (§4 Rule 8.1, 8.7).
- ❌ Generate "god widgets" that mix layout, styling, networking, and validation in one file.
- ❌ Copy a widget with minor tweaks instead of parameterizing the original (composition over configuration, Rule 8.3).
- ❌ Put `Navigator`/`AutoRouter` calls, snackbars, or dialogs inside domain/data layers.
- ❌ Let a `DioException`, `NetworkErrorResult`, or `NetworkResult<T>` leak past the Data layer — always resolve to a Domain Model or `Failure` (§5.4, §6).
- ❌ Use `dynamic` typing to avoid modeling data properly — define explicit Freezed models/entities.
- ❌ Hardcode user-facing strings, colors, or spacing — use `slang` and theme tokens (Rule 7, Rule 8.8).
- ❌ Leave TODOs, raw `print()`/`debugPrint()` calls, or commented-out code in delivered output. NEVER use raw `print()` or `debugPrint()`; always use `flutter_remote_logging` via `LoggerMixin` / `LoggerMixinConst` / `Logger`.
- ❌ Omit logging when generating or modifying code — the agent must ALWAYS add structured logging across all business layers (Repositories, Use Cases, Cubits/BLoCs, and Services).
- ❌ Skip null-safety diligence (no unchecked `!` on values that can realistically be null).

- ❌ Create a Local Entity "just in case" when the feature has no offline requirement (§5).

