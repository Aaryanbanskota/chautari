import 'package:flutter/foundation.dart';

abstract final class DevAuth {
  static const enabled =
      kDebugMode && bool.fromEnvironment('USE_MOCK_AUTH', defaultValue: true);

  static const email = 'dev@chautari.local';
  static const password = 'ChautariDev123!';
  static const communityName = 'Chautari Development Community';
  static const communityDescription =
      'A safe seeded community for local UI and feature testing.';

  static bool matches({required String email, required String password}) =>
      email.trim().toLowerCase() == DevAuth.email &&
      password == DevAuth.password;
}
