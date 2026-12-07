---
trigger: glob
globs: "lib/di/**"
---
> **Suggested Antigravity activation:** Glob — `lib/di/**`. Set this in the Customizations panel for this rule file.

---

### ⚙️ Rule 2: Dependency Injection Rules (`injectable` + `get_it`)

1. **Use Annotations**: Mark repositories with `@LazySingleton(as: AbstractRepository)`, use cases with `@injectable`, and BLoCs with `@injectable`.
2. **Third-Party & Async Registration via `@module`**: Register `Dio`, `Fresh<JwtToken>`, `DioNetworkInvoker`, `FlutterSecureStorage`, and `AppEnv` inside module classes. Register `LoggingRepository` (remote logging initialization) with `@preResolve` and `@singleton` so logging is fully initialized before any service or UI runs.
3. **Constructor Injection Only**: Never call `GetIt.I<T>()` inside a `View`, feature widget, ViewModel, UseCase, or Repository. Inject all dependencies via class constructors — this is what makes Dependency Inversion (§1) real rather than aspirational. The **only** sanctioned exception is a screen's `<Feature>Page` composition-root wrapper, whose sole job is resolving the BLoC via GetIt and handing off to the `<Feature>View` — see §4 Rule 8.13.

```dart
// GOOD: Constructor injection with Injectable
@injectable
class GetUserProfileUseCase {
  final UserRepository _repository;

  GetUserProfileUseCase(this._repository);

  // Returns Right(User) on success, or Left(Failure) on error (see 11-model-mapping-error-handling.md).
  Future<Either<Failure, User>> call(int id) => _repository.getUser(id);
}
```

---

## 7. Dependency Injection Rules — Recap of Registration Targets

| What | Where | Annotation |
| :--- | :--- | :--- |
| `Dio` | `di/modules/network_module.dart` | `@module` + `@lazySingleton` |
| `Fresh<JwtToken>` | `di/modules/network_module.dart` | `@module` + `@lazySingleton` |
| `DioNetworkInvoker` | `di/modules/network_module.dart` | `@module` + `@lazySingleton` |
| `FlutterSecureStorage` | `di/modules/auth_module.dart` | `@module` + `@lazySingleton` |
| `SecureTokenStorage` | `data/repositories/secure_token_storage.dart` | `@lazySingleton` |
| `SessionRefresher` | `data/repositories/session_refresher.dart` | `@lazySingleton` |
| `AppEnv` | `config/env/*_env.dart` | `@Singleton(as: AppEnv)` |
| `LoggerNetworkInvoker` | `data/network/invoker/logger_network_invoker.dart` | `@singleton` |
| `LoggingRepository` (`LoggingRepositoryImpl`) | `data/repositories/logging_repository_impl.dart` | `@Singleton(as: LoggingRepository)` + `@preResolve` |
| Repositories (e.g. `AuthRepositoryImpl`) | `data/repositories/*_impl.dart` | `@LazySingleton(as: AbstractRepository)` |
| Use Cases (e.g. `LoginUseCase`) | `domain/use_cases/**/*.dart` | `@injectable` |
| Feature BLoCs/Cubits | `ui/features/<feature>/viewmodel/*.dart` | `@injectable` |
| Global Auth State (`LoginCubit`) | `ui/core/bloc/login/login_cubit.dart` | `@lazySingleton` |
| Route Guards (`AuthGuard`) | `routing/guards/*.dart` | `@singleton` |

