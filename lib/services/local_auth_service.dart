import 'package:shared_preferences/shared_preferences.dart';

class LocalAuthService {
  static const _keyUsername = 'username';
  static const _keyPassword = 'password';
  static const _keyLoggedIn = 'isLoggedIn';

  /// Seed default account (sekali saja).
  /// Kamu bisa ganti default-nya.
  Future<void> ensureSeedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final hasUser = prefs.containsKey(_keyUsername) && prefs.containsKey(_keyPassword);
    if (!hasUser) {
      await prefs.setString(_keyUsername, 'admin');
      await prefs.setString(_keyPassword, 'admin123');
    }
  }

  Future<bool> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final savedU = prefs.getString(_keyUsername) ?? '';
    final savedP = prefs.getString(_keyPassword) ?? '';

    final ok = username == savedU && password == savedP;
    await prefs.setBool(_keyLoggedIn, ok);
    return ok;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, false);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }
}
