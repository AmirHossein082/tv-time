import '../datasources/local/auth_local_datasource.dart';
import '../models/user_model.dart';

class AuthRepository {
  AuthRepository(this._local);

  final AuthLocalDataSource _local;

  Future<AppUser> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
    String? avatarPath,
    String? bio,
  }) =>
      _local.register(
        firstName: firstName,
        lastName: lastName,
        username: username,
        email: email,
        password: password,
        avatarPath: avatarPath,
        bio: bio,
      );

  Future<AppUser> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) =>
      _local.login(email: email, password: password, rememberMe: rememberMe);

  Future<void> logout() => _local.logout();

  Future<AppUser?> getCurrentUser() => _local.getCurrentUser();

  Future<void> updateUser(AppUser user) => _local.updateUser(user);

  Future<void> resetPassword(String email, String newPassword) =>
      _local.resetPassword(email, newPassword);

  Future<PasswordResetOtp> requestPasswordResetCode(String email) =>
      _local.requestPasswordResetCode(email);

  Future<void> verifyPasswordResetCode({
    required String email,
    required String code,
  }) =>
      _local.verifyPasswordResetCode(email: email, code: code);

  Future<void> setBiometricEnabled(bool enabled) =>
      _local.setBiometricEnabled(enabled);

  bool isBiometricEnabled() => _local.isBiometricEnabled();
}
