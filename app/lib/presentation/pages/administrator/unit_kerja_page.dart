import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/unit_kerja_controller.dart';
import '../../../core/routes/app_routes.dart';

class UnitKerjaPage extends GetView<UnitKerjaController> {
  const UnitKerjaPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Unit Kerja'),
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
              if (controller.isLoading.value && controller.unitList.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.unitList.isEmpty) {
                return const Center(child: Text('Tidak ada data unit kerja'));
              }

              return RefreshIndicator(
                onRefresh: controller.onRefresh,
                child: ListView.builder(
                  controller: controller.scrollController,
                  itemCount: controller.unitList.length + 1,
                  itemBuilder: (context, index) {
                    if (index == controller.unitList.length) {
                      return Obx(() => controller.hasMore.value
                          ? const Center(
                              child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(),
                            ))
                          : const SizedBox.shrink());
                    }

                    final unit = controller.unitList[index];
                    return _buildUnitRow(unit, index);
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Todo: Add create unit functionality
          Get.snackbar('Info', 'Fitur Tambah Unit belum tersedia');
        },
        child: const Icon(Icons.add),
        tooltip: 'Tambah Unit Baru',
      ),
    );
  }

  Widget _buildSearchSection() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        controller: controller.searchController,
        decoration: InputDecoration(
          hintText: 'Cari Kode / SIPD / Deskripsi...',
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
              flex: 2,
              child:
                  Text('SIPD', style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 5,
              child: Text('Deskripsi',
                  style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(
              flex: 1,
              child: Text('Aksi',
                  style: TextStyle(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center)),
        ],
      ),
    );
  }

  Widget _buildUnitRow(unit, int index) {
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
                  Text('${index + 1}', style: const TextStyle(fontSize: 12))),
          Expanded(
              flex: 2,
              child: Text(unit.kode, style: const TextStyle(fontSize: 12))),
          Expanded(
              flex: 2,
              child: Text(unit.kodeSipd, style: const TextStyle(fontSize: 12))),
          Expanded(
              flex: 5,
              child:
                  Text(unit.deskripsi, style: const TextStyle(fontSize: 12))),
          Expanded(
              flex: 1,
              child: PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.more_vert, size: 20),
                onSelected: (value) {
                  if (value == 'edit') {
                    Get.snackbar('Info', 'Edit ${unit.kode}');
                  } else if (value == 'delete') {
                    Get.snackbar('Info', 'Delete ${unit.kode}');
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Hapus'),
                  ),
                ],
              )),
        ],
      ),
    );
  }
}
