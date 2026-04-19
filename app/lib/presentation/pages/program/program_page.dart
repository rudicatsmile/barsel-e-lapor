import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';
import '../../controllers/program_controller.dart';

class ProgramPage extends GetView<ProgramController> {
  const ProgramPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.offNamed(AppRoutes.dashboard),
        ),
        title: const Text('Program SKPD'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await controller.fetchPrograms(refresh: true);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildTable(),
              const SizedBox(height: 80), // Bottom padding for FAB if needed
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

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Unit Section
        Row(
          children: [
            const SizedBox(
              width: 40,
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
              child: Obx(() {
                return DropdownSearch<Map<String, dynamic>>(
                  items: (filter, loadProps) => controller.searchUnits(filter),
                  itemAsString: (item) => item['deskripsi'],
                  compareFn: (item1, item2) => item1['kode'] == item2['kode'],
                  selectedItem: controller.selectedUnit.value,
                  onChanged: (item) {
                    if (item != null) {
                      controller.onUnitSelected(item);
                    }
                  },
                  popupProps: PopupProps.menu(
                    showSearchBox: true,
                    searchDelay: const Duration(milliseconds: 500),
                    menuProps: MenuProps(
                      backgroundColor: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    itemBuilder: (context, item, isDisabled, isSelected) {
                      return ListTile(
                        title: Text(item['kode'],
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 11)),
                        subtitle: Text(item['deskripsi'],
                            style: const TextStyle(fontSize: 12)),
                        selected: isSelected,
                        dense: true,
                      );
                    },
                    loadingBuilder: (context, searchEntry) => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    emptyBuilder: (context, searchEntry) => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: Text('No records found',
                            style: TextStyle(color: Colors.grey)),
                      ),
                    ),
                    fit: FlexFit.loose,
                    constraints: const BoxConstraints(maxHeight: 300),
                  ),
                  decoratorProps: DropDownDecoratorProps(
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                        borderSide: const BorderSide(color: Colors.blue),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      hintText: 'Cari Unit...',
                      hintStyle: const TextStyle(fontSize: 12),
                    ),
                    baseStyle: const TextStyle(fontSize: 12),
                  ),
                  dropdownBuilder: (context, selectedItem) {
                    return Text(
                      selectedItem?['deskripsi'] ?? 'Cari Unit...',
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    );
                  },
                );
              }),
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
              onTap: () => controller.fetchPrograms(refresh: true),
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
                if (controller.isLoading.value && controller.programs.isEmpty) {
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
                        label: Text('Unit SIPD',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(
                        label: Text('Program',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(
                        label: Text('Action',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: controller.programs.map((program) {
                    return DataRow(cells: [
                      DataCell(Text(program.no.toString(),
                          textAlign: TextAlign.center)),
                      DataCell(Text(program.kode, textAlign: TextAlign.center)),
                      DataCell(
                          Text(program.unitSipd, textAlign: TextAlign.center)),
                      DataCell(
                        Container(
                          width: 300,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(program.program,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: Colors.blue)),
                              const SizedBox(height: 4),
                              Text(program.subProgram,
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
