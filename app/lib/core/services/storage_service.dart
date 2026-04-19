import 'package:get/get.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  late FlutterSecureStorage _secureStorage;
  late SharedPreferences _prefs;

  Future<StorageService> init() async {
    _secureStorage = const FlutterSecureStorage();
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // Token
  Future<void> writeToken(String token) async {
    await _secureStorage.write(key: 'token', value: token);
  }

  Future<String?> readToken() async {
    return await _secureStorage.read(key: 'token');
  }

  Future<void> removeToken() async {
    await _secureStorage.delete(key: 'token');
  }

  // Refresh Token
  Future<void> writeRefreshToken(String token) async {
    await _secureStorage.write(key: 'refresh_token', value: token);
  }

  Future<String?> readRefreshToken() async {
    return await _secureStorage.read(key: 'refresh_token');
  }

  Future<void> removeRefreshToken() async {
    await _secureStorage.delete(key: 'refresh_token');
  }

  // User Data (stored as JSON string)
  Future<void> writeUser(String userJson) async {
    await _prefs.setString('user_data', userJson);
  }

  String? readUser() {
    return _prefs.getString('user_data');
  }

  Future<void> removeUser() async {
    await _prefs.remove('user_data');
  }

  // First Open Flag
  Future<void> writeFirstOpen(bool value) async {
    await _prefs.setBool('first_open', value);
  }

  bool isFirstOpen() {
    return _prefs.getBool('first_open') ?? true;
  }

  // Clear all
  Future<void> clear() async {
    await removeToken();
    await removeRefreshToken();
    await removeUser();
    // Do not clear first_open flag on logout
  }
}
