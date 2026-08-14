import 'dart:convert';

import 'package:crypto/crypto.dart';

class PasswordHasher {
  static String hash(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }

  static String generateSalt() {
    return DateTime.now().microsecondsSinceEpoch.toRadixString(16);
  }
}
