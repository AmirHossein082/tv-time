import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/network/api_client.dart';
import '../data/datasources/local/auth_local_datasource.dart';
import '../data/datasources/local/hive_storage.dart';
import '../data/datasources/local/user_data_local_datasource.dart';
import '../data/datasources/remote/tmdb_remote_datasource.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/media_repository.dart';
import '../data/repositories/user_data_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main()');
});

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final tmdbRemoteDataSourceProvider = Provider<TmdbRemoteDataSource>((ref) {
  return TmdbRemoteDataSource(ref.watch(apiClientProvider));
});

final mediaRepositoryProvider = Provider<MediaRepository>((ref) {
  return TmdbMediaRepository(ref.watch(tmdbRemoteDataSourceProvider));
});

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSource(ref.watch(sharedPreferencesProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(authLocalDataSourceProvider));
});

final userDataLocalDataSourceProvider = Provider<UserDataLocalDataSource>((ref) {
  return UserDataLocalDataSource();
});

final userDataRepositoryProvider = Provider<UserDataRepository>((ref) {
  return UserDataRepository(ref.watch(userDataLocalDataSourceProvider));
});

/// بعد از هر تغییر در دادهٔ کاربر (فهرست، امتیاز و ...) افزایش می‌یابد
/// تا صفحات وابسته دوباره ساخته شوند.
final userDataRevisionProvider = StateProvider<int>((ref) => 0);

void bumpUserDataRevision(WidgetRef ref) {
  ref.read(userDataRevisionProvider.notifier).state++;
}

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<AppUser?>>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

class AuthNotifier extends StateNotifier<AsyncValue<AppUser?>> {
  AuthNotifier(this._repository) : super(const AsyncValue.loading()) {
    _load();
  }

  final AuthRepository _repository;

  Future<void> _load() async {
    state = const AsyncValue.loading();
    try {
      final user = await _repository.getCurrentUser();
      // اگر ورود بیومتریک فعال باشد، تا تأیید بیومتریک عضو حساب نمی‌شود
      if (user != null && _repository.isBiometricEnabled()) {
        state = const AsyncValue.data(null);
      } else {
        state = AsyncValue.data(user);
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    try {
      final user = await _repository.login(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      state = AsyncValue.data(user);
    } catch (error) {
      rethrow;
    }
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
    String? avatarPath,
    String? bio,
  }) async {
    try {
      final user = await _repository.register(
        firstName: firstName,
        lastName: lastName,
        username: username,
        email: email,
        password: password,
        avatarPath: avatarPath,
        bio: bio,
      );
      state = AsyncValue.data(user);
    } catch (error) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AsyncValue.data(null);
  }

  Future<void> updateProfile(AppUser user) async {
    await _repository.updateUser(user);
    state = AsyncValue.data(user);
  }

  Future<void> refresh() => _load();

  /// بعد از تأیید بیومتریک، نشست ذخیره‌شده را باز می‌کند
  Future<void> restoreSessionAfterBiometric() async {
    final user = await _repository.getCurrentUser();
    state = AsyncValue.data(user);
  }
}

Future<void> initializeApp(SharedPreferences prefs) async {
  await HiveStorage.init();
}
