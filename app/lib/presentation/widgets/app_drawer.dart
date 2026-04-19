import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../../core/routes/app_routes.dart';

class AppDrawer extends GetView<AuthController> {
  final Color _backgroundColor = const Color(0xFF34495E); // Dark Blue-Grey
  final Color _activeColor = const Color(0xFFF1C40F); // Yellow
  final Color _textColor = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: _backgroundColor,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _buildHeader(context),
            _buildMenuItem(
              icon: Icons.payments,
              text: 'Realisasi APBD',
              onTap: () => _navigateTo(AppRoutes.realisasiApbd),
              isSelected: Get.currentRoute == AppRoutes.realisasiApbd,
            ),
            _buildMenuItem(
              icon: Icons.shopping_cart,
              text: 'Realisasi Belanja',
              onTap: () => _navigateTo(AppRoutes.realisasiBelanja),
              isSelected: Get.currentRoute == AppRoutes.realisasiBelanja,
            ),
            _buildMenuItem(
              icon: Icons.dashboard,
              text: 'Dashboard',
              onTap: () => _navigateTo(AppRoutes.dashboard),
              isSelected: Get.currentRoute == AppRoutes.dashboard,
            ),
            _buildExpandableMenu(
              icon: Icons.summarize,
              text: 'Report',
              children: [
                _buildSubMenuItem(text: 'Report SPP/SPM', onTap: () {}),
                _buildSubMenuItem(text: 'Report SP2D', onTap: () {}),
              ],
            ),
            _buildExpandableMenu(
              icon: Icons.admin_panel_settings,
              text: 'Administrator',
              children: [
                _buildSubMenuItem(
                  text: 'Unit Kerja',
                  icon: Icons.work,
                  onTap: () => _navigateTo(AppRoutes.unitKerja),
                ),
                _buildSubMenuItem(
                  text: 'Jenis SPP/SPM',
                  icon: Icons.description,
                  onTap: () => _navigateTo(AppRoutes.jenisSppSpm),
                ),
                _buildSubMenuItem(
                  text: 'Syarat & Kelengkapan',
                  icon: Icons.checklist,
                  onTap: () => _navigateTo(AppRoutes.syaratKelengkapan),
                ),
              ],
            ),
            _buildExpandableMenu(
              icon: Icons.settings,
              text: 'SKPD Setting',
              children: [
                _buildSubMenuItem(
                    text: 'Profile',
                    onTap: () => _navigateTo(AppRoutes.profile)),
                _buildSubMenuItem(
                    text: 'Program',
                    onTap: () => _navigateTo(AppRoutes.program)),
                _buildSubMenuItem(
                  text: 'Kegiatan',
                  onTap: () => _navigateTo(AppRoutes.kegiatan),
                ),
              ],
            ),
            const Divider(color: Colors.white24),
            _buildMenuItem(
              icon: Icons.logout,
              text: 'Logout',
              onTap: () {
                Get.back();
                controller.logout();
              },
              color: Colors.redAccent,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _navigateTo(String route) {
    Get.back(); // Close drawer
    if (Get.currentRoute != route) {
      Get.offNamed(route);
    }
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 50, bottom: 20, left: 20, right: 20),
      color: const Color(0xFF2C3E50), // Slightly darker for header
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'E-',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'LOKET BAYAR',
                style: TextStyle(
                  color: _activeColor,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Obx(() {
            final user = controller.user.value;
            return Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.white,
                  child: Text(
                    (user?.nama ?? 'U').substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      fontSize: 20,
                      color: _backgroundColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.nama ?? 'User',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        user?.username ?? '-',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    bool isSelected = false,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon,
          color: color ?? (isSelected ? _activeColor : Colors.lightBlueAccent)),
      title: Text(
        text,
        style: TextStyle(
          color: color ?? (isSelected ? _activeColor : _textColor),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onTap: onTap,
    );
  }

  Widget _buildSubMenuItem({
    required String text,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 54, right: 16),
      leading: Icon(icon ?? Icons.circle,
          color: _activeColor, size: icon != null ? 16 : 8),
      title: Text(
        text,
        style: TextStyle(
          color: _textColor,
          fontSize: 14,
        ),
      ),
      onTap: onTap,
      dense: true,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _buildExpandableMenu({
    required IconData icon,
    required String text,
    required List<Widget> children,
  }) {
    return Theme(
      data: Get.theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        leading: Icon(icon, color: Colors.lightBlueAccent),
        title: Text(
          text,
          style: TextStyle(
            color: _textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconColor: _activeColor,
        collapsedIconColor: Colors.white54,
        children: children,
      ),
    );
  }
}
