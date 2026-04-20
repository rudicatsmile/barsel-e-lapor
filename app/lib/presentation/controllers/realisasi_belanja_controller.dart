import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/realisasi_apbd_model.dart';
import '../../data/models/realisasi_apbd_detail_model.dart';
import '../../data/models/realisasi_filter_option_model.dart';
import '../../data/providers/api_provider.dart';

class RealisasiBelanjaController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  var isLoadingFilter = false.obs;
  var isLoadingData = false.obs;
  var tahunOptions = <RealisasiFilterOptionModel>[].obs;
  var periodeOptions = <RealisasiFilterOptionModel>[].obs;
  var dataList = <RealisasiApbdModel>[].obs;
  var selectedTahun = ''.obs;
  var selectedPeriode = ''.obs;
  var showValidationError = false.obs;
  var errorMessage = ''.obs;
  var currentPage = 1.obs;
  var hasMore = true.obs;
  var totalItems = 0.obs;
  var detailList = <RealisasiApbdDetailModel>[].obs;
  var isLoadingDetail = false.obs;
  var detailErrorMessage = ''.obs;
  var selectedDetailKdrekening = ''.obs;
  var selectedDetailNmrekening = ''.obs;
  final int limit = 20;
  CancelToken? _cancelToken;

  final ScrollController scrollController = ScrollController();
  static const double _scrollThreshold = 300.0;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    fetchFilterOptions();
  }

  @override
  void onClose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    _cancelToken?.cancel();
    super.onClose();
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.position.pixels;
    if (maxScroll - currentScroll <= _scrollThreshold) {
      loadMore();
    }
  }

  Future<void> fetchFilterOptions() async {
    isLoadingFilter.value = true;
    errorMessage.value = '';
    try {
      final response = await apiProvider.getRealisasiApbdFilters();
      if (response.statusCode == 200 && response.data['success'] == true) {
        final yearsRaw = response.data['data']['years'] as List? ?? [];
        final periodsRaw = response.data['data']['periods'] as List? ?? [];
        tahunOptions.value = yearsRaw
            .map((e) => RealisasiFilterOptionModel.fromJson(e))
            .toList();
        periodeOptions.value = periodsRaw
            .map((e) => RealisasiFilterOptionModel.fromJson(e))
            .toList();
        if (tahunOptions.isNotEmpty && selectedTahun.value.isEmpty) {
          selectedTahun.value = tahunOptions.first.value;
        }
        if (periodeOptions.isNotEmpty && selectedPeriode.value.isEmpty) {
          selectedPeriode.value = periodeOptions.first.value;
        }
      } else {
        errorMessage.value = 'Gagal memuat pilihan filter';
      }
    } catch (e) {
      errorMessage.value = 'Terjadi kesalahan saat memuat filter';
    } finally {
      isLoadingFilter.value = false;
    }
  }

  void onSelectTahun(String? value) {
    selectedTahun.value = value ?? '';
    showValidationError.value = false;
  }

  void onSelectPeriode(String? value) {
    selectedPeriode.value = value ?? '';
    showValidationError.value = false;
  }

  bool _isFilterValid() {
    final valid =
        selectedTahun.value.isNotEmpty && selectedPeriode.value.isNotEmpty;
    showValidationError.value = !valid;
    return valid;
  }

  Future<void> tampilkanData() async {
    if (!_isFilterValid()) {
      Get.snackbar('Validasi', 'Tahun dan periode wajib dipilih');
      return;
    }
    _cancelToken?.cancel('New search');
    currentPage.value = 1;
    hasMore.value = true;
    await fetchData();
  }

  Future<void> fetchData() async {
    if (isLoadingData.value || !_isFilterValid()) {
      return;
    }
    isLoadingData.value = true;
    errorMessage.value = '';
    if (currentPage.value == 1) {
      _cancelToken?.cancel('New search');
    }
    _cancelToken = CancelToken();
    await _fetchDataInner();
  }

  Future<void> _fetchDataInner() async {
    try {
      final response = await apiProvider.getRealisasiBelanja(
        tahun: selectedTahun.value,
        periode: selectedPeriode.value,
        page: currentPage.value,
        limit: limit,
        cancelToken: _cancelToken,
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        final List data = response.data['data'];
        final pagination = response.data['pagination'];
        if (currentPage.value == 1) {
          dataList.clear();
        }
        if (data.isNotEmpty) {
          dataList.addAll(data.map((e) => RealisasiApbdModel.fromJson(e)));
        }
        totalItems.value = pagination['total_items'] ?? 0;
        final totalPages = pagination['total_pages'] ?? 0;
        hasMore.value = currentPage.value < totalPages;
        if (dataList.isEmpty) {
          errorMessage.value = 'Data realisasi belanja tidak ditemukan';
        }
      } else {
        if (currentPage.value == 1) {
          dataList.clear();
        }
        errorMessage.value = response.data['message']?.toString() ??
            'Gagal memuat data realisasi belanja';
      }
    } catch (e) {
      if (e is DioException && CancelToken.isCancel(e)) {
      } else {
        if (currentPage.value == 1) {
          dataList.clear();
        }
        if (e is DioException) {
          final statusCode = e.response?.statusCode;
          if (statusCode == 400) {
            errorMessage.value =
                e.response?.data['message']?.toString() ?? 'Filter tidak valid';
          } else if (statusCode == 404) {
            errorMessage.value =
                'Endpoint realisasi_belanja.php tidak ditemukan (404) pada ${ApiProvider.baseUrl}. Pastikan file API sudah terpasang di server.';
          } else if (statusCode == 401) {
            errorMessage.value =
                'Sesi anda telah berakhir. Silakan login ulang.';
          } else {
            errorMessage.value = 'Terjadi kesalahan koneksi';
          }
        } else {
          errorMessage.value = 'Terjadi kesalahan: $e';
        }
      }
    } finally {
      isLoadingData.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingData.value || !hasMore.value) return;
    isLoadingData.value = true;
    currentPage.value++;
    _cancelToken = CancelToken();
    await _fetchDataInner();
  }

  Future<void> onRefresh() async {
    if (!_isFilterValid()) {
      return;
    }
    _cancelToken?.cancel('Refresh');
    currentPage.value = 1;
    hasMore.value = true;
    await fetchData();
  }

  Future<void> fetchDetail(String kdunit) async {
    isLoadingDetail.value = true;
    detailErrorMessage.value = '';
    detailList.clear();
    selectedDetailKdrekening.value = '';
    selectedDetailNmrekening.value = '';

    try {
      final response = await apiProvider.getRealisasiBelanjaDetail(
        kdunit: kdunit,
        tahun: selectedTahun.value,
        periode: selectedPeriode.value,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final List data = response.data['data'] ?? [];
        detailList.value =
            data.map((e) => RealisasiApbdDetailModel.fromJson(e)).toList();

        if (detailList.isEmpty) {
          detailErrorMessage.value = 'Tidak ada detail data';
        }
      } else {
        detailErrorMessage.value =
            response.data['message']?.toString() ?? 'Gagal memuat detail';
      }
    } catch (e) {
      if (e is DioException) {
        final statusCode = e.response?.statusCode;
        if (statusCode == 404) {
          detailErrorMessage.value =
              'Endpoint get_belanja_detail.php tidak ditemukan (404) pada ${ApiProvider.baseUrl}. Pastikan file API sudah terpasang di server.';
        } else {
          detailErrorMessage.value = e.response?.data['message']?.toString() ??
              'Terjadi kesalahan koneksi';
        }
      } else {
        detailErrorMessage.value = 'Terjadi kesalahan: $e';
      }
    } finally {
      isLoadingDetail.value = false;
    }
  }

  void selectDetailKdrekening(RealisasiApbdDetailModel detail) {
    if (!detail.isValidKdrekening) {
      Get.snackbar('Validasi', 'Kode rekening tidak ditemukan di ta_rekngaji');
      return;
    }
    selectedDetailKdrekening.value = detail.kdrekening;
    selectedDetailNmrekening.value = detail.nmrekening;
    Get.snackbar('Dipilih', detail.nmrekening);
  }
}
