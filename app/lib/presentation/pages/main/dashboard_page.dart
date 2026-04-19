import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/main_controller.dart';
import '../../widgets/app_drawer.dart';

class DashboardPage extends GetView<MainController> {
  final AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      drawer: AppDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildWelcomeCard(),
            const SizedBox(height: 16),
            _buildSummaryCards(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hello, selamat pagi !',
              style: TextStyle(
                color: Color(0xFF0D47A1), // Dark Blue
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            RichText(
              text: const TextSpan(
                style: TextStyle(color: Colors.black87, fontSize: 14),
                children: [
                  TextSpan(text: 'Selamat datang di aplikasi '),
                  TextSpan(
                    text: 'e-Bayar',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: '.'),
                ],
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Aplikasi ini bertujuan untuk mempermudah transaksi pembayaran',
              style: TextStyle(color: Colors.black87, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Obx(() {
              final user = authController.user.value;
              final nama = user?.nama ?? 'User';
              final unit = user?.kdunit ?? 'SYSTEM';
              // Constructing the sentence: "Saat ini anda sedang login sebagai [Nama] dari [Unit]."
              return Text(
                'Saat ini anda sedang login sebagai $nama dari $unit.',
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Column(
      children: [
        _buildSummaryCard(
          title: 'DAFTAR TUGAS',
          icon: Icons.folder_open,
          iconColor: Colors.amber,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBlueBoldText('0 Pengajuan'),
              const SizedBox(height: 4),
              const Text('0 Bundel Dokumen', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildSummaryCard(
          title: 'PESAN UNTUK ANDA',
          icon: Icons.mail_outline,
          iconColor: Colors.orange,
          content: _buildBlueBoldText('0'),
        ),
        const SizedBox(height: 12),
        _buildSummaryCard(
          title: 'DOKUMEN PENGAJUAN',
          icon: Icons.picture_as_pdf,
          iconColor: Colors.red,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBlueBoldText('0 File Upload'),
              const SizedBox(height: 4),
              const Text('0 MB', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget content,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              // decoration: BoxDecoration(
              //   color: iconColor.withOpacity(0.1),
              //   shape: BoxShape.circle,
              // ),
              child: Icon(icon, size: 40, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  content,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlueBoldText(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF0D47A1),
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
