import 'dart:convert';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../core/services/storage_service.dart';
import '../../data/providers/api_provider.dart';
import '../../data/models/user_model.dart';
import '../../core/routes/app_routes.dart';

class AuthController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Login fields
  final RxBool rememberMe = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserFromStorage();
  }

  void _loadUserFromStorage() {
    final userJson = _storageService.readUser();
    if (userJson != null) {
      try {
        user.value = UserModel.fromJson(jsonDecode(userJson));
      } catch (e) {
        print('Error loading user: $e');
        _storageService.removeUser();
      }
    }
  }

  Future<void> login(String username, String password) async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response =
          await _apiProvider.login(username, password, rememberMe.value);

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final token = data['access_token'] ?? data['token'];
        final refreshToken = data['refresh_token'];
        final userData = data['user'];

        // Save token
        if (token != null) {
          await _storageService.writeToken(token);
        }
        if (refreshToken != null) {
          await _storageService.writeRefreshToken(refreshToken);
        }

        // Save user
        final userModel = UserModel.fromJson(userData);
        user.value = userModel;
        await _storageService.writeUser(jsonEncode(userModel.toJson()));
        await _storageService.writeFirstOpen(false);
        
        Get.offAllNamed(AppRoutes.realisasiBelanja);
      } else {
        errorMessage.value = response.data['message'] ?? 'Login failed';
      }
    } on DioException catch (e) {
      if (e.response != null) {
        errorMessage.value = e.response?.data['message'] ?? 'Server error';
      } else {
        errorMessage.value = 'Connection error. Please check your internet.';
      }
    } catch (e) {
      errorMessage.value = 'An unexpected error occurred: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _storageService.clear();
    user.value = null;
    Get.offAllNamed(AppRoutes.login);
  }
}
