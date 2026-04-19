import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/jenis_spp_spm_controller.dart';
import '../../../core/routes/app_routes.dart';

class JenisSppSpmPage extends GetView<JenisSppSpmController> {
  const JenisSppSpmPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jenis SPP/SPM'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.offNamed(AppRoutes.dashboard),
        ),
      ),
      body: Column(
        children: [
          _buildSearchSection(),
          _buildTableHeader(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.jenisList.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.jenisList.isEmpty) {
                return const Center(
                    child: Text('Tidak ada data Jenis SPP/SPM'));
              }

              return RefreshIndicator(
                onRefresh: controller.onRefresh,
                child: ListView.builder(
                  controller: controller.scrollController,
                  itemCount: controller.jenisList.length + 1,
                  itemBuilder: (context, index) {
                    if (index == controller.jenisList.length) {
                      return Obx(() => controller.hasMore.value
                          ? const Center(
                              child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(),
                            ))
                          : const SizedBox.shrink());
                    }

                    final item = controller.jenisList[index];
                    return _buildItemRow(item, index);
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Todo: Add create functionality
          Get.snackbar('Info', 'Fitur Tambah Baru belum tersedia');
        },
        child: const Icon(Icons.add),
        tooltip: 'Tambah Baru',
      ),
    );
  }

  Widget _buildSearchSection() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        controller: controller.searchController,
        decoration: InputDecoration(
          hintText: 'Search...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        ),
        onChanged: controller.onSearchChanged,
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      color: Colors.grey[200],
      child: Row(
        children: const [
          Expanded(
              flex: 1,
              child: Text('No', style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 2,
              child:
                  Text('Kode', style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 4,
              child: Text('Jenis SPP/SPM',
                  style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 3,
              child: Text('Kelompok',
                  style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 2,
              child: Text('Action',
                  style: TextStyle(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center)),
        ],
      ),
    );
  }

  Widget _buildItemRow(item, int index) {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
        color: index % 2 == 0 ? Colors.white : Colors.grey.shade50,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              flex: 1,
              child:
                  Text('${index + 1}.', style: const TextStyle(fontSize: 12))),
          Expanded(
              flex: 2,
              child: Text(item.kode, style: const TextStyle(fontSize: 12))),
          Expanded(
              flex: 4,
              child: Text(item.jenis, style: const TextStyle(fontSize: 12))),
          Expanded(
              flex: 3,
              child: Text(item.kelompok, style: const TextStyle(fontSize: 12))),
          Expanded(
              flex: 2,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => Get.snackbar('Info', 'Edit ${item.kode}'),
                    child: const Icon(Icons.edit, size: 20, color: Colors.blue),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => Get.snackbar('Info', 'Delete ${item.kode}'),
                    child:
                        const Icon(Icons.delete, size: 20, color: Colors.grey),
                  ),
                ],
              )),
        ],
      ),
    );
  }
}
