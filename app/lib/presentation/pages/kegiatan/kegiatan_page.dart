import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../controllers/kegiatan_controller.dart';
import '../../../data/models/kegiatan_model.dart';
import '../../../data/models/program_model.dart';

class KegiatanPage extends GetView<KegiatanController> {
  const KegiatanPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.offNamed(AppRoutes.dashboard),
        ),
        title: const Text('Kegiatan SKPD'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await controller.fetchKegiatan(refresh: true);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 16),
              _buildTable(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        label: const Text('Tambah Baru'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.grey.shade200,
        foregroundColor: Colors.green,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Unit Section
        Row(
          children: [
            const SizedBox(
              width: 60,
              child:
                  Text('Unit', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 8),
            // Unit Code
            Container(
              width: 60,
              height: 35,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(4),
                color: Colors.white,
              ),
              alignment: Alignment.center,
              child: Obx(() => Text(
                    controller.userUnitCode.value,
                    style: const TextStyle(fontSize: 12),
                    textAlign: TextAlign.center,
                  )),
            ),
            const SizedBox(width: 8),
            // Unit Name
            Expanded(
              child: Container(
                height: 35,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(4),
                  color: Colors.white,
                ),
                alignment: Alignment.centerLeft,
                child: Obx(() => Text(
                      controller.userUnitName.value,
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    )),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Program Section
        Row(
          children: [
            const SizedBox(
              width: 60,
              child: Text('Program',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 8),
            // Program Code
            InkWell(
              onTap: () => _showProgramDialog(context),
              child: Container(
                width: 60,
                height: 35,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(4),
                  color: Colors.white,
                ),
                alignment: Alignment.center,
                child: Obx(() => Text(
                      controller.selectedProgramCode.value.isEmpty
                          ? '...'
                          : controller.selectedProgramCode.value,
                      style: const TextStyle(fontSize: 12),
                      textAlign: TextAlign.center,
                    )),
              ),
            ),
            const SizedBox(width: 8),
            // Program Name
            Expanded(
              child: InkWell(
                onTap: () => _showProgramDialog(context),
                child: Container(
                  height: 35,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(4),
                    color: Colors.white,
                  ),
                  alignment: Alignment.centerLeft,
                  child: Obx(() => Text(
                        controller.selectedProgramName.value.isEmpty
                            ? 'Pilih Program...'
                            : controller.selectedProgramName.value,
                        style: const TextStyle(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      )),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Search and Show Section
        Row(
          children: [
            // Search
            const Text('Search', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 35,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue.shade700, width: 1),
                  borderRadius: BorderRadius.circular(4),
                  color: Colors.white,
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    const Icon(Icons.search, size: 16, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: controller.searchController,
                        style: const TextStyle(fontSize: 12),
                        decoration: const InputDecoration(
                          hintText: 'search',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.only(bottom: 12),
                        ),
                        onSubmitted: (value) {
                          controller.onSearchChanged(value);
                          controller.submitSearch();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 4),
            // Refresh Button
            InkWell(
              onTap: () => controller.fetchKegiatan(refresh: true),
              child: Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.refresh, size: 24, color: Colors.green),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Show Entries
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Text('Show', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(4),
                color: Colors.white,
              ),
              child: Obx(() => DropdownButton<int>(
                    value: controller.selectedShowEntries.value,
                    underline: const SizedBox(),
                    isDense: true,
                    items: [20, 50, 100, 150, 200, 250, 300, 350, 400, 450, 500]
                        .map((int value) {
                      return DropdownMenuItem<int>(
                        value: value,
                        child: Text(value.toString(),
                            style: const TextStyle(fontSize: 12)),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      if (newValue != null) {
                        controller.updateShowEntries(newValue);
                      }
                    },
                  )),
            ),
          ],
        ),
      ],
    );
  }

  void _showProgramDialog(BuildContext context) {
    controller.fetchProgramsForSelection();
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Container(
          width: double.maxFinite,
          height: 400,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pilih Program',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: Obx(() {
                  if (controller.isLoadingPrograms.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return ListView.separated(
                    itemCount: controller.availablePrograms.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final program = controller.availablePrograms[index];
                      return ListTile(
                        dense: true,
                        title: Text(program.program,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600)),
                        subtitle: Text(program.kode,
                            style: const TextStyle(fontSize: 12)),
                        onTap: () {
                          controller.selectProgram(program);
                          Get.back();
                        },
                      );
                    },
                  );
                }),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTable() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        color: Colors.white,
      ),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: Get.width - 32),
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.kegiatanList.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                return DataTable(
                  headingRowColor:
                      MaterialStateProperty.all(Colors.grey.shade100),
                  dataRowHeight: 80,
                  horizontalMargin: 12,
                  columnSpacing: 16,
                  border: TableBorder(
                    verticalInside:
                        BorderSide(color: Colors.grey.shade300, width: 1),
                    horizontalInside:
                        BorderSide(color: Colors.grey.shade300, width: 1),
                    bottom: BorderSide(color: Colors.grey.shade300, width: 1),
                  ),
                  columns: const [
                    DataColumn(
                        label: Text('No',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(
                        label: Text('Kode',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(
                        label: Text('Kegiatan',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(
                        label: Text('Action',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: controller.kegiatanList.map((kegiatan) {
                    return DataRow(cells: [
                      DataCell(Text(kegiatan.no.toString(),
                          textAlign: TextAlign.center)),
                      DataCell(
                          Text(kegiatan.kode, textAlign: TextAlign.center)),
                      DataCell(
                        Container(
                          width: 400, // Wider for Kegiatan title
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(kegiatan.kegiatan,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.blue)),
                              const SizedBox(height: 4),
                              Text(
                                  kegiatan.subUnit.isNotEmpty
                                      ? kegiatan.subUnit
                                      : kegiatan.program,
                                  style: const TextStyle(
                                      fontStyle: FontStyle.italic,
                                      color: Colors.grey,
                                      fontSize: 11)),
                            ],
                          ),
                        ),
                      ),
                      DataCell(Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () {},
                            child: const Icon(Icons.edit_note,
                                color: Colors.blue, size: 24),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () {},
                            child: const Icon(Icons.delete_outline,
                                color: Colors.blue, size: 24),
                          ),
                        ],
                      )),
                    ]);
                  }).toList(),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
