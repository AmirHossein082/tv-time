import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/user_model.dart';
import 'providers.dart';

/// کاربر مهمان = بدون لاگین
final isGuestProvider = Provider<bool>((ref) {
  final auth = ref.watch(authStateProvider);
  return auth.maybeWhen(data: (user) => user == null, orElse: () => true);
});

/// کاربر عضو = لاگین‌شده
final isMemberProvider = Provider<bool>((ref) {
  return !ref.watch(isGuestProvider);
});

final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authStateProvider).valueOrNull;
});
