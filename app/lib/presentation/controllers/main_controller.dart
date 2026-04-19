import 'package:get/get.dart';
import '../../core/constants/app_constants.dart';

class MainController extends GetxController {
  final RxInt selectedIndex = 0.obs;

  void changeIndex(int index) {
    selectedIndex.value = index;
  }
  
  List<Map<String, dynamic>> get menus => AppConstants.dashboardMenus;
}
