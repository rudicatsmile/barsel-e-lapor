import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/realisasi_belanja_controller.dart';
import '../../../data/models/realisasi_apbd_model.dart';
import '../../../data/models/realisasi_apbd_detail_model.dart';
import '../../widgets/app_drawer.dart';

class RealisasiBelanjaPage extends GetView<RealisasiBelanjaController> {
  const RealisasiBelanjaPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Realisasi Belanja'),
        centerTitle: true,
        backgroundColor: const Color(0xFF34495E),
      ),
      drawer: AppDrawer(),
      body: SafeArea(
        child: Obx(
          () => Column(
            children: [
              _buildFilterSection(context),
              Expanded(child: _buildDataSection()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSection(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 420;
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: isSmall ? double.infinity : 170,
                child: DropdownButtonFormField<String>(
                  value: controller.selectedTahun.value.isEmpty
                      ? null
                      : controller.selectedTahun.value,
                  decoration: const InputDecoration(
                    labelText: 'Tahun',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  isExpanded: true,
                  items: controller.tahunOptions
                      .map((item) => DropdownMenuItem<String>(
                            value: item.value,
                            child: Text(item.label),
                          ))
                      .toList(),
                  onChanged: controller.isLoadingFilter.value
                      ? null
                      : controller.onSelectTahun,
                ),
              ),
              SizedBox(
                width: isSmall ? double.infinity : 220,
                child: DropdownButtonFormField<String>(
                  value: controller.selectedPeriode.value.isEmpty
                      ? null
                      : controller.selectedPeriode.value,
                  decoration: const InputDecoration(
                    labelText: 'Periode',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  isExpanded: true,
                  items: controller.periodeOptions
                      .map((item) => DropdownMenuItem<String>(
                            value: item.value,
                            child: Text(item.label),
                          ))
                      .toList(),
                  onChanged: controller.isLoadingFilter.value
                      ? null
                      : controller.onSelectPeriode,
                ),
              ),
              SizedBox(
                width: isSmall ? double.infinity : 140,
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: controller.isLoadingData.value
                        ? null
                        : controller.tampilkanData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                    ),
                    child: const Text('Tampilkan'),
                  ),
                ),
              ),
            ],
          ),
          if (controller.isLoadingFilter.value)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: LinearProgressIndicator(),
            ),
          if (controller.showValidationError.value)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'Tahun dan periode wajib dipilih sebelum menampilkan data',
                style: TextStyle(color: Colors.red),
              ),
            ),
          if (controller.tahunOptions.isEmpty &&
              controller.periodeOptions.isEmpty &&
              !controller.isLoadingFilter.value)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'Data filter tahun/periode kosong',
                style: TextStyle(color: Colors.orange),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDataSection() {
    if (controller.isLoadingData.value && controller.dataList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage.value.isNotEmpty &&
        controller.dataList.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            controller.errorMessage.value,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (controller.dataList.isEmpty) {
      return const Center(
        child: Text('Pilih filter tahun dan periode untuk menampilkan data'),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.onRefresh,
      child: ListView.builder(
        controller: controller.scrollController,
        itemCount: controller.dataList.length +
            (controller.hasMore.value && controller.isLoadingData.value
                ? 1
                : 0),
        itemBuilder: (context, index) {
          if (index == controller.dataList.length) {
            return const Padding(
              padding: EdgeInsets.all(10),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final item = controller.dataList[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: InkWell(
              onTap: () => _showDetailPopup(context, item),
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.no}. ${item.namaUnit}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'APBD',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          item.apbdFormatted,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const Divider(height: 18),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Realisasi',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                        ),
                        Text(
                          item.unitTotalFormatted,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${_formatPercentage(item.percentage)}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _getPercentageColor(item.percentage),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatPercentage(double percentage) {
    return percentage.toStringAsFixed(2).replaceAll('.', ',');
  }

  Color _getPercentageColor(double percentage) {
    if (percentage >= 90) return Colors.green;
    if (percentage >= 70) return Colors.orange;
    return Colors.red;
  }

  void _showDetailPopup(BuildContext context, RealisasiApbdModel item) {
    controller.fetchDetail(item.kodeUnit);

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detail Realisasi Belanja',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.namaUnit,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('APBD',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(item.apbdFormatted),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Realisasi',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(item.unitTotalFormatted),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Obx(() {
                  if (controller.isLoadingDetail.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.detailErrorMessage.value.isNotEmpty) {
                    return Center(
                      child: Text(
                        controller.detailErrorMessage.value,
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  if (controller.detailList.isEmpty) {
                    return const Center(child: Text('Tidak ada detail data'));
                  }
                  return ListView.separated(
                    itemCount: controller.detailList.length + 1,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 4,
                          ),
                          color: Colors.grey[100],
                          child: const Text(
                            'Kode Rekening',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        );
                      }

                      final detail = controller.detailList[index - 1];
                      final pct = detail.prosentaseRealisasi;
                      final rekeningLabel = detail.nmrekening.isNotEmpty
                          ? detail.nmrekening
                          : 'Kode rekening tidak ditemukan';

                      final paguText = detail.jumlahFormatted;
                      final realisasiText = detail.realisasiFormatted;
                      final pctText = RealisasiApbdDetailModel.formatPersentase(
                        pct,
                      );
                      final isSmall = MediaQuery.of(context).size.width < 420;
                      final labelStyle = TextStyle(
                        fontSize: isSmall ? 12 : 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      );
                      final valueStyle = TextStyle(
                        fontSize: isSmall ? 12 : 14,
                      );
                      final labelWidth = isSmall ? 92.0 : 110.0;
                      const rowGap = 8.0;

                      return InkWell(
                        onTap: () => controller.selectDetailKdrekening(detail),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 8,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rekeningLabel,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: detail.isValidKdrekening
                                      ? null
                                      : Colors.red,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                detail.kdrekening,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Layout ini setara flexbox: label fixed-width (left) + value expanded (right).
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: labelWidth,
                                    child: Text('Pagu', style: labelStyle),
                                  ),
                                  const SizedBox(width: rowGap),
                                  Expanded(
                                    child: Text(
                                      paguText,
                                      textAlign: TextAlign.right,
                                      softWrap: true,
                                      style: valueStyle,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: labelWidth,
                                    child: Text('Realisasi', style: labelStyle),
                                  ),
                                  const SizedBox(width: rowGap),
                                  Expanded(
                                    child: Text(
                                      realisasiText,
                                      textAlign: TextAlign.right,
                                      softWrap: true,
                                      style: valueStyle,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: labelWidth,
                                    child:
                                        Text('Persentase', style: labelStyle),
                                  ),
                                  const SizedBox(width: rowGap),
                                  Expanded(
                                    child: Text(
                                      pctText,
                                      textAlign: TextAlign.right,
                                      softWrap: true,
                                      style: valueStyle.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: _getDetailPercentageColor(pct),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getDetailPercentageColor(double percentage) {
    if (percentage > 80) return Colors.green;
    if (percentage >= 50) return Colors.orange;
    return Colors.red;
  }
}
