import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage();

  static const _tokenKey = 'rakhi_token';
  static const _userKey  = 'rakhi_user';

  static Future<void> saveToken(String token) async =>
      await _storage.write(key: _tokenKey, value: token);

  static Future<String?> getToken() async =>
      await _storage.read(key: _tokenKey);

  static Future<void> deleteToken() async =>
      await _storage.delete(key: _tokenKey);

  static Future<void> saveUser(String userJson) async =>
      await _storage.write(key: _userKey, value: userJson);

  static Future<String?> getUser() async =>
      await _storage.read(key: _userKey);

  static Future<void> clear() async => await _storage.deleteAll();
}
