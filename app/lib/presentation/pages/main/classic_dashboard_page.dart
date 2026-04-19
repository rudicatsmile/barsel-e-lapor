import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/main_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/app_drawer.dart';

class ClassicDashboardPage extends GetView<MainController> {
  final AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Lama'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authController.logout(),
          ),
        ],
      ),
      drawer: AppDrawer(),
      body: Column(
        children: [
          _buildUserInfoCard(context),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: controller.menus.length,
              itemBuilder: (context, index) {
                final menu = controller.menus[index];
                return _buildMenuCard(context, menu);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfoCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      color: Theme.of(context).primaryColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            final user = authController.user.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selamat Datang,',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.nama ?? 'User',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user?.username ?? '-',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                if (user != null && user.kdunit.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    user.kdunit,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, Map<String, dynamic> menu) {
    Color parseColor(String hexColor) {
      hexColor = hexColor.replaceAll('#', '');
      if (hexColor.length == 6) {
        hexColor = 'FF' + hexColor;
      }
      return Color(int.parse(hexColor, radix: 16));
    }

    final color = parseColor(menu['color']);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          Get.snackbar('Info', 'Menu ${menu['title']} belum tersedia');
        },
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: _buildIcon(menu['icon'], color),
            ),
            const SizedBox(height: 12),
            Text(
              menu['title'],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(String iconPath, Color color) {
    // Fallback to Icons since SVGs might be missing
    IconData iconData = Icons.grid_view;
    if (iconPath.contains('sp2d')) {
      iconData = Icons.description;
    } else if (iconPath.contains('spm')) {
      iconData = Icons.request_page;
    } else if (iconPath.contains('spj')) {
      iconData = Icons.receipt_long;
    } else if (iconPath.contains('pajak')) {
      iconData = Icons.monetization_on;
    } else if (iconPath.contains('report')) {
      iconData = Icons.bar_chart;
    } else if (iconPath.contains('setting')) {
      iconData = Icons.settings;
    }

    return Icon(iconData, size: 32, color: color);
  }
}
