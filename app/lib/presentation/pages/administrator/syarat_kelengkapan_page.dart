import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/syarat_kelengkapan_controller.dart';
import '../../../core/routes/app_routes.dart';

class SyaratKelengkapanPage extends GetView<SyaratKelengkapanController> {
  const SyaratKelengkapanPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Syarat & Kelengkapan'),
        centerTitle: true,
        backgroundColor: const Color(0xFF34495E), // Dark Blue-Grey
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.offNamed(AppRoutes.dashboard),
        ),
      ),
      body: Column(
        children: [
          // Filter & Search Section
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('SPP / SPM',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _showFilterModal(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        Obx(() => Text(
                              controller.kodeJenis.value,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            )),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Obx(() => Text(
                                controller.selectedJenisLabel.value.isEmpty
                                    ? 'Pilih Jenis SPP/SPM...'
                                    : controller.selectedJenisLabel.value,
                                overflow: TextOverflow.ellipsis,
                              )),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller.searchController,
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                  ),
                  onChanged: controller.updateSearch,
                ),
              ],
            ),
          ),

          // Table Header
          _buildTableHeader(),

          // List Data
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.syaratList.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.syaratList.isEmpty) {
                return const Center(
                  child: Text('Tidak ada data ditemukan'),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.onRefresh,
                child: ListView.separated(
                  controller: controller.scrollController,
                  itemCount: controller.syaratList.length +
                      (controller.hasMore.value ? 1 : 0),
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    if (index == controller.syaratList.length) {
                      return const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final item = controller.syaratList[index];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 12),
                      color: index % 2 == 0 ? Colors.white : Colors.grey[50],
                      child: Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: Text(
                              '${index + 1}.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              item.kode,
                              textAlign: TextAlign.center,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ),
                          Expanded(
                            flex: 6,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 8.0),
                              child: Text(item.deskripsi),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: () =>
                                      Get.snackbar('Info', 'Edit ${item.kode}'),
                                  child: const Icon(Icons.edit,
                                      size: 20, color: Colors.blue),
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: () => Get.snackbar(
                                      'Info', 'Delete ${item.kode}'),
                                  child: const Icon(Icons.delete,
                                      size: 20, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.snackbar('Info', 'Tambah Data Baru');
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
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
              child: Text('No',
                  style: TextStyle(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center)),
          Expanded(
              flex: 2,
              child: Text('Kode',
                  style: TextStyle(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center)),
          Expanded(
              flex: 6,
              child: Padding(
                padding: EdgeInsets.only(left: 8.0),
                child: Text('Jenis Persyaratan',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              )),
          Expanded(
              flex: 2,
              child: Text('Action',
                  style: TextStyle(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center)),
        ],
      ),
    );
  }

  void _showFilterModal(BuildContext context) {
    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pilih Jenis SPP/SPM',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: Obx(() {
                if (controller.jenisSppSpmList.isEmpty) {
                  return const Center(
                      child: Text('Tidak ada data Jenis SPP/SPM'));
                }
                return ListView.separated(
                  itemCount: controller.jenisSppSpmList.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final item = controller.jenisSppSpmList[index];
                    return ListTile(
                      title: Text('${item.kode} - ${item.jenis}'),
                      subtitle: Text(item.kelompok),
                      selected: item.kode == controller.kodeJenis.value,
                      onTap: () {
                        controller.updateFilter(item.kode);
                        Get.back();
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}
