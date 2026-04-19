import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/profile_controller.dart';
import '../../widgets/app_drawer.dart';

class ProfilePage extends GetView<ProfileController> {
  @override
  Widget build(BuildContext context) {
    // If controller not registered, find it (should be done in binding)
    // Get.put(ProfileController(apiProvider: Get.find()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: const Color(0xFF2C3E50),
        foregroundColor: Colors.white,
      ),
      drawer: AppDrawer(),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  controller.errorMessage.value,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: controller.fetchProfile,
                  child: const Text('Retry'),
                )
              ],
            ),
          );
        }

        final profile = controller.profile.value;
        final skpd = profile?.skpd;
        final user = profile?.user;

        if (profile == null) {
          return const Center(child: Text('No profile data found'));
        }

        return RefreshIndicator(
          onRefresh: controller.fetchProfile,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('Identitas SKPD'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Kode', skpd?.kode)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTextField('SIPD', skpd?.kodesipd)),
                  ],
                ),
                const SizedBox(height: 12),
                _buildTextField('SKPD', skpd?.deskripsi),
                const SizedBox(height: 12),
                _buildTextField('No. Telpon', skpd?.noTelponA),
                if (skpd?.noTelponB != null && skpd!.noTelponB!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildTextField('', skpd?.noTelponB),
                ],
                const SizedBox(height: 24),
                _buildSectionHeader('Data Pimpinan'),
                const SizedBox(height: 16),
                _buildTextField('Nama Pimpinan', skpd?.nmKepala),
                const SizedBox(height: 12),
                _buildTextField('Nip Pimpinan', skpd?.nipKepala),
                const SizedBox(height: 12),
                _buildTextField('Jabatan Pimpinan', skpd?.jbtKepala),
                const SizedBox(height: 12),
                _buildTextField('Pangkat Pimpinan', skpd?.pktKepala),
                const SizedBox(height: 12),
                _buildTextField('Alamat', skpd?.alamat, maxLines: 3),
                const SizedBox(height: 24),
                _buildSectionHeader('Data Bendahara'),
                const SizedBox(height: 16),
                _buildTextField('Nama Bendahara', skpd?.nmBendahara),
                const SizedBox(height: 12),
                _buildTextField('Nip Bendahara', skpd?.nipBendahara),
                const SizedBox(height: 12),
                _buildTextField('Jabatan Bendahara', skpd?.jbtBendahara),
                const SizedBox(height: 12),
                _buildTextField('Pangkat Bendahara', skpd?.pktBendahara),
                const SizedBox(height: 24),
                _buildSectionHeader('Data PPK-SKPD'),
                const SizedBox(height: 16),
                _buildTextField('Nama PPK-SKPD', skpd?.nmPpk),
                const SizedBox(height: 12),
                _buildTextField('Nip PPK-SKPD', skpd?.nipPpk),
                const SizedBox(height: 12),
                _buildTextField('Jabatan PPK-SKPD', skpd?.jbtPpk),
                const SizedBox(height: 12),
                _buildTextField('Pangkat PPK-SKPD', skpd?.pktPpk),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: controller.saveProfile,
                    icon: const Icon(Icons.save),
                    label: const Text('Save'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[200],
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C3E50),
          ),
        ),
        const Divider(thickness: 1.5),
      ],
    );
  }

  Widget _buildTextField(String label, String? value, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
        ],
        TextFormField(
          key: ValueKey(value), // Force rebuild when value changes
          initialValue: value ?? '-',
          readOnly: true, // Set to false if editing is implemented
          maxLines: maxLines,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            isDense: true,
          ),
          style: const TextStyle(fontSize: 14),
        ),
      ],
    );
  }
}
