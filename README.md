# Flutter Architecture & Coding Ruleset

A modular Flutter Clean Architecture ruleset and skill pack for AI coding agents (built for Antigravity's `.agents/rules/` and `.agents/skills/` with progressive disclosure, and easy to adapt for Cursor, Windsurf, or Claude Code).

Passive coding constraints live in `rules/` (scoped with `always_on`, `glob`, or `model_decision` frontmatter), while multi-step workflows and setup runbooks live in `skills/` so they are loaded only on demand.

## Reference Stack

- **Architecture:** Clean Architecture (`UI → Domain ← Data`), Feature-First layout, mandatory UseCases
- **State Management:** `flutter_bloc` (Cubit-first) + `freezed`
- **DI & Routing:** `get_it` + `injectable`, `auto_route`
- **Networking & Errors:** `dio` + `dart_network_layer` + `fresh_dio`, `fpdart` (`Either<Failure, T>`)
- **Config, i18n & Logging:** `envied`, `slang`, `flutter_remote_logging`
- **Auth:** Classic JWT (access + refresh tokens via `flutter_secure_storage` and `fresh_dio`)

## Usage

Copy `rules/` and `skills/` into your Flutter project's `.agents/` directory:

```bash
mkdir -p .agents/rules .agents/skills
cp rules/*.md .agents/rules/
cp -r skills/* .agents/skills/
```

How Antigravity loads them:
- **Rules (`always_on`)** — lightweight cross-cutting constraints (`01`, `13`, `16`) loaded every session.
- **Rules (`glob`)** — auto-loaded only when editing matching paths (e.g. `lib/ui/**`, `lib/data/**`).
- **Rules (`model_decision`)** — loaded when relevant to the current task.
- **Skills (`SKILL.md`)** — loaded on demand when running a multi-step workflow or setup procedure.

## Rules Overview (`rules/`)

| File | Trigger | Summary |
| :--- | :--- | :--- |
| [`01-principles-solid-dry.md`](rules/01-principles-solid-dry.md) | Always On | SOLID and DRY principles mapped to the Flutter stack |
| [`02-tech-stack.md`](rules/02-tech-stack.md) | Model Decision | Approved package list and single-stack policy |
| [`03-directory-layout.md`](rules/03-directory-layout.md) | Model Decision | Feature-first `lib/` layout and Page/View structure |
| [`04-layer-boundaries.md`](rules/04-layer-boundaries.md) | Glob (`lib/**`) | Strict `UI → Domain ← Data` import boundaries |
| [`05-dependency-injection.md`](rules/05-dependency-injection.md) | Glob (`lib/di/**`) | `injectable`/`get_it` annotations and constructor injection |
| [`06-bloc-state-management.md`](rules/06-bloc-state-management.md) | Glob (bloc/cubit) | Cubit-first state management, immutable states, mandatory UseCases |
| [`07-navigation-routing.md`](rules/07-navigation-routing.md) | Glob (`lib/routing/**`) | `auto_route` conventions and UseCase-backed route guards |
| [`08-networking.md`](rules/08-networking.md) | Glob (`lib/data/**`) | `dart_network_layer` + `dio` commands, DTOs, and `NetworkResult` mapping |
| [`09-env-i18n-config.md`](rules/09-env-i18n-config.md) | Glob (config/i18n) | `envied` environment config and `slang` translations |
| [`10-widget-composition.md`](rules/10-widget-composition.md) | Glob (`lib/ui/**`) | Flutter-native widget rules, `const`, accessibility, Page/View split |
| [`11-model-mapping-error-handling.md`](rules/11-model-mapping-error-handling.md) | Glob (data/domain/error) | DTO → Domain mapping, conditional Local Entities, sealed `Failure` + `Either` |
| [`12-testing-naming-style-ci.md`](rules/12-testing-naming-style-ci.md) | Model Decision | Layer-boundary CI check, test mirroring, formatting/lint rules |
| [`13-must-not-do.md`](rules/13-must-not-do.md) | Always On | Core guardrails and forbidden patterns |
| [`15-analysis-options.md`](rules/15-analysis-options.md) | Model Decision | Standard `analysis_options.yaml` (`very_good_analysis`) |
| [`16-naming-conventions.md`](rules/16-naming-conventions.md) | Always On | File, class, Cubit/BLoC, repository, and DTO naming rules |

## Skills Overview (`skills/`)

| Skill | Summary |
| :--- | :--- |
| [`add-flutter-feature`](skills/add-flutter-feature/SKILL.md) | End-to-end checklist for adding a new feature or API endpoint (includes [`check_layer_boundaries.sh`](skills/add-flutter-feature/scripts/check_layer_boundaries.sh)) |
| [`setup-jwt-auth`](skills/setup-jwt-auth/SKILL.md) | Classic JWT auth setup with `fresh_dio`, `flutter_secure_storage`, `AuthGuard`, and `LoginCubit` |
| [`setup-remote-logging`](skills/setup-remote-logging/SKILL.md) | `flutter_remote_logging` startup order, `@preResolve` DI wiring, and local-only loggers |

## Customizing for Your Project

This repository is meant as a starting point. Edit [`rules/02-tech-stack.md`](rules/02-tech-stack.md) if your project uses different packages, and remove or adapt optional skills (such as `setup-remote-logging` or `setup-jwt-auth`) to match your backend and architecture.
