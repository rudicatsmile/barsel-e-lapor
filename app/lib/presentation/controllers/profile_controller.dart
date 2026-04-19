import 'package:get/get.dart';
import '../../data/providers/api_provider.dart';
import '../../data/models/profile_model.dart';

class ProfileController extends GetxController {
  final ApiProvider apiProvider;

  ProfileController({required this.apiProvider});

  var isLoading = true.obs;
  var errorMessage = ''.obs;
  var profile = Rxn<ProfileModel>();

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    try {
      isLoading(true);
      errorMessage('');
      final response = await apiProvider.getProfile();
      if (response.statusCode == 200 && response.data['success'] == true) {
        profile.value = ProfileModel.fromJson(response.data['data']);
      } else {
        errorMessage.value = response.data['message'] ?? 'Failed to load profile';
      }
    } catch (e) {
      errorMessage.value = 'Error: $e';
    } finally {
      isLoading(false);
    }
  }

  Future<void> saveProfile() async {
    // Implement save logic here
    Get.snackbar('Info', 'Fitur simpan belum tersedia di mobile', snackPosition: SnackPosition.BOTTOM);
  }
}
