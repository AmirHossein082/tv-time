import 'dart:convert';
import 'dart:math';

import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/password_hasher.dart';
import '../../models/user_model.dart';
import 'hive_storage.dart';

class PasswordResetOtp {
  const PasswordResetOtp({
    required this.code,
    required this.expiresAt,
  });

  final String code;
  final DateTime expiresAt;
}

class AuthLocalDataSource {
  AuthLocalDataSource(this._prefs);

  final SharedPreferences _prefs;
  static const _sessionUserIdKey = 'session_user_id';
  static const _sessionExpiryKey = 'session_expiry';
  static const _biometricEnabledKey = 'biometric_enabled';
  static const _resetEmailKey = 'reset_email';
  static const _resetCodeKey = 'reset_code';
  static const _resetExpiryKey = 'reset_expiry';
  static const _resetVerifiedKey = 'reset_verified';

  Box<String> get _usersBox => HiveStorage.box(HiveBoxes.users);
  Box<String> get _sessionBox => HiveStorage.box(HiveBoxes.session);

  Future<AppUser> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
    String? avatarPath,
    String? bio,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedUsername = username.trim().toLowerCase();

    if (_emailExists(normalizedEmail)) {
      throw AuthException('این ایمیل قبلاً ثبت شده است.');
    }
    if (_usernameExists(normalizedUsername)) {
      throw AuthException('این نام کاربری قبلاً ثبت شده است.');
    }

    final salt = PasswordHasher.generateSalt();
    final user = AppUser(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      username: normalizedUsername,
      email: normalizedEmail,
      passwordHash: PasswordHasher.hash(password, salt),
      passwordSalt: salt,
      avatarPath: avatarPath,
      bio: bio?.trim(),
    );

    await _usersBox.put(user.id, jsonEncode(user.toJson()));
    await _saveSession(user.id);
    return user;
  }

  Future<AppUser> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final user = _findByEmail(email.trim().toLowerCase());
    if (user == null) {
      throw AuthException('ایمیل یا رمز عبور اشتباه است.');
    }

    final hash = PasswordHasher.hash(password, user.passwordSalt);
    if (hash != user.passwordHash) {
      throw AuthException('ایمیل یا رمز عبور اشتباه است.');
    }

    if (rememberMe) {
      await _saveSession(user.id);
    } else {
      await _clearSession();
    }
    return user;
  }

  Future<void> logout() async {
    await _clearSession();
    await _prefs.setBool(_biometricEnabledKey, false);
  }

  Future<void> _clearSession() async {
    await _prefs.remove(_sessionUserIdKey);
    await _prefs.remove(_sessionExpiryKey);
    await _sessionBox.delete('current_user_id');
  }

  Future<AppUser?> getCurrentUser() async {
    final userId = _prefs.getString(_sessionUserIdKey) ??
        _sessionBox.get('current_user_id');
    if (userId == null) return null;

    final expiry = _prefs.getInt(_sessionExpiryKey);
    if (expiry != null && DateTime.now().millisecondsSinceEpoch > expiry) {
      await logout();
      return null;
    }

    final raw = _usersBox.get(userId);
    if (raw == null) return null;
    return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> updateUser(AppUser user) async {
    final normalizedEmail = user.email.trim().toLowerCase();
    final normalizedUsername = user.username.trim().toLowerCase();
    final others = _allUsers().where((existing) => existing.id != user.id);

    if (others.any((existing) => existing.email == normalizedEmail)) {
      throw AuthException('این ایمیل قبلاً ثبت شده است.');
    }
    if (others.any((existing) => existing.username == normalizedUsername)) {
      throw AuthException('این نام کاربری قبلاً ثبت شده است.');
    }

    await _usersBox.put(
      user.id,
      jsonEncode(
        user
            .copyWith(email: normalizedEmail, username: normalizedUsername)
            .toJson(),
      ),
    );
  }

  Future<PasswordResetOtp> requestPasswordResetCode(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final user = _findByEmail(normalizedEmail);
    if (user == null) {
      throw AuthException('کاربری با این ایمیل یافت نشد.');
    }

    final code = _generateOtpCode();
    final expiresAt = DateTime.now().add(const Duration(minutes: 10));

    await _prefs.setString(_resetEmailKey, normalizedEmail);
    await _prefs.setString(_resetCodeKey, code);
    await _prefs.setInt(_resetExpiryKey, expiresAt.millisecondsSinceEpoch);
    await _prefs.setBool(_resetVerifiedKey, false);

    return PasswordResetOtp(code: code, expiresAt: expiresAt);
  }

  Future<void> verifyPasswordResetCode({
    required String email,
    required String code,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    _ensureResetRequestExists(normalizedEmail);

    final storedCode = _prefs.getString(_resetCodeKey);
    final expiry = _prefs.getInt(_resetExpiryKey);
    if (storedCode == null || expiry == null) {
      throw AuthException('درخواست بازیابی یافت نشد. دوباره تلاش کنید.');
    }
    if (DateTime.now().millisecondsSinceEpoch > expiry) {
      await _clearPasswordResetState();
      throw AuthException('کد تأیید منقضی شده است. دوباره درخواست دهید.');
    }
    if (storedCode != code.trim()) {
      throw AuthException('کد تأیید اشتباه است.');
    }

    await _prefs.setBool(_resetVerifiedKey, true);
  }

  Future<void> resetPassword(String email, String newPassword) async {
    final normalizedEmail = email.trim().toLowerCase();
    _ensureResetRequestExists(normalizedEmail);

    final verified = _prefs.getBool(_resetVerifiedKey) ?? false;
    if (!verified) {
      throw AuthException('ابتدا کد ارسال‌شده به ایمیل را تأیید کنید.');
    }

    final user = _findByEmail(normalizedEmail);
    if (user == null) {
      throw AuthException('کاربری با این ایمیل یافت نشد.');
    }

    final salt = PasswordHasher.generateSalt();
    final updated = user.copyWith(
      passwordSalt: salt,
      passwordHash: PasswordHasher.hash(newPassword, salt),
    );
    await updateUser(updated);
    await _clearPasswordResetState();
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _prefs.setBool(_biometricEnabledKey, enabled);
  }

  bool isBiometricEnabled() => _prefs.getBool(_biometricEnabledKey) ?? false;

  bool _emailExists(String email) => _allUsers().any((user) => user.email == email);

  bool _usernameExists(String username) =>
      _allUsers().any((user) => user.username == username);

  AppUser? _findByEmail(String email) {
    try {
      return _allUsers().firstWhere((user) => user.email == email);
    } catch (_) {
      return null;
    }
  }

  List<AppUser> _allUsers() {
    return _usersBox.values
        .map((raw) => AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveSession(String userId) async {
    final expiry = DateTime.now().add(AppConstants.sessionDuration);
    await _prefs.setString(_sessionUserIdKey, userId);
    await _prefs.setInt(_sessionExpiryKey, expiry.millisecondsSinceEpoch);
    await _sessionBox.put('current_user_id', userId);
  }

  void _ensureResetRequestExists(String email) {
    final storedEmail = _prefs.getString(_resetEmailKey);
    if (storedEmail == null || storedEmail != email) {
      throw AuthException('ابتدا کد بازیابی را درخواست کنید.');
    }
  }

  Future<void> _clearPasswordResetState() async {
    await _prefs.remove(_resetEmailKey);
    await _prefs.remove(_resetCodeKey);
    await _prefs.remove(_resetExpiryKey);
    await _prefs.remove(_resetVerifiedKey);
  }

  String _generateOtpCode() {
    final random = Random.secure();
    return List.generate(6, (_) => random.nextInt(10)).join();
  }
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
