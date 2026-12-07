---
trigger: glob
globs: "lib/data/**"
---
> **Suggested Antigravity activation:** Glob — `lib/data/**`. Set this in the Customizations panel for this rule file.

---

### 🌐 Rule 5: Networking (`dart_network_layer` + `dio`)

This project uses `dart_network_layer_core` + `dart_network_layer_dio` on top of `dio`, with `fpdart` (`Either<Failure, T>`) to bridge network responses to Domain models and `Failure` types.

1. **Define API commands and DTOs under `lib/data/network/`:**
   - Place `RequestCommand<T extends Schema>` subclasses in `lib/data/network/commands/` (one command per endpoint, e.g. `get_user_command.dart`).
   - Place API `Schema` DTOs in `lib/data/network/dtos/` (using `json_annotation` / `freezed` as needed).
   - Keep a shared base request class if cross-cutting request headers or default options are needed.

2. **Configure Dio, `Fresh<JwtToken>`, and `DioNetworkInvoker` in `lib/di/modules/network_module.dart`:**

```dart
// lib/di/modules/network_module.dart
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
          log.severe('Permanent auth rejection during refresh; revoking token', e, s);
          throw RevokeTokenException();
        } on Object catch (e, s) {
          log.warning('Transient error during token refresh (offline/network drop)', e, s);
          rethrow;
        }
      },
    );
  }

  @lazySingleton
  Dio dio(AppEnv env, Fresh<JwtToken> fresh) =>
      Dio(BaseOptions(baseUrl: env.apiBaseUrl))
        ..interceptors.add(fresh);

  @lazySingleton
  DioNetworkInvoker invoker(Dio dio) => DioNetworkInvoker(dio: dio);
}
```

3. **Send commands and pattern-match `NetworkResult<T>` — never leak network internals past the Data layer.**
   Never leak `DioException`, `NetworkErrorResult`, or raw `NetworkResult<T>` into the Domain or UI layers. Map `NetworkResult<T>` directly to native `Failure` types (`ApiFailure`, `NetworkFailure`) or `Right(data.toDomain())` via Dart 3 pattern matching:

```dart
// lib/data/repositories/user_repository_impl.dart
import 'package:fpdart/fpdart.dart';
import 'package:my_app/core/error/failure.dart';
import 'package:my_app/domain/models/user.dart';
import 'package:my_app/domain/repositories/user_repository.dart';

@LazySingleton(as: UserRepository)
class UserRepositoryImpl with LoggerMixin<UserRepositoryImpl> implements UserRepository {
  final DioNetworkInvoker _invoker;
  UserRepositoryImpl(this._invoker);

  @override
  Future<Either<Failure, User>> getUser(int id) async {
    final result = await _invoker.send(GetUserCommand(id: id));

    return switch (result) {
      SuccessResponseResult<UserDto>(:final data) => right(data.toDomain()),
      SpecifiedResponseResult(:final statusCode, :final data) =>
        left(ApiFailure(statusCode: statusCode, raw: data)),
      NetworkErrorResult(:final error) => left(NetworkFailure(error.message)),
    };
  }
}
```

   > **💡 DRY Mapper Extension:**
   > Extract a shared extension in `lib/data/mappers/network_result_mapper.dart` to avoid repeating the `switch` across repositories:
   >
   > ```dart
   > extension NetworkResultToEitherX<T> on NetworkResult<T> {
   >   Either<Failure, R> toEither<R>(R Function(T data) onSuccess) {
   >     return switch (this) {
   >       SuccessResponseResult<T>(:final data) => right(onSuccess(data)),
   >       SpecifiedResponseResult(:final statusCode, :final data) =>
   >         left(ApiFailure(statusCode: statusCode, raw: data)),
   >       NetworkErrorResult(:final error) => left(NetworkFailure(error.message)),
   >     };
   >   }
   > }
   >
   > // Usage in repositories:
   > @override
   > Future<Either<Failure, User>> getUser(int id) async {
   >   final result = await _invoker.send(GetUserCommand(id: id));
   >   return result.toEither((dto) => dto.toDomain());
   > }
   > ```

4. **Repositories translate `NetworkResult<T>` into `Either<Failure, T>`:**
   - Success is wrapped in `Right(domainModel)`.
   - Failure is mapped to `Failure` subclasses (`ApiFailure`, `NetworkFailure`, `UnknownFailure`) from `lib/core/error/failure.dart` and wrapped in `Left(failure)`.
   - Domain repository interfaces (`Future<Either<Failure, User>>`) remain completely decoupled from `dio` and `dart_network_layer`.

5. **Authentication & Token Lifecycle:**
   All JWT authentication architecture, `SessionRefresher`, `SecureTokenStorage`, auth UseCases, route guarding, and `LoginCubit` are detailed in the `setup-jwt-auth` skill.
