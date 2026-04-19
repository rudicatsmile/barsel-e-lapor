import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../data/models/syarat_kelengkapan_model.dart';
import '../../data/models/jenis_spp_spm_model.dart';
import '../../data/providers/api_provider.dart';

class SyaratKelengkapanController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  var isLoading = false.obs;
  var syaratList = <SyaratKelengkapanModel>[].obs;
  var currentPage = 1.obs;
  var limit = 20;
  var hasMore = true.obs;
  var searchQuery = ''.obs;
  var totalItems = 0.obs;

  // Filter
  var kodeJenis = 'S01'.obs;
  var jenisSppSpmList = <JenisSppSpmModel>[].obs;
  var selectedJenisLabel = ''.obs;

  CancelToken? _cancelToken;
  final ScrollController scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchJenisSppSpm(); // Fetch filter options first
    fetchSyaratKelengkapan();
    
    scrollController.addListener(() {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        loadMore();
      }
    });

    // Debounce search
    debounce(searchQuery, (_) {
      currentPage.value = 1;
      hasMore.value = true;
      fetchSyaratKelengkapan();
    }, time: const Duration(milliseconds: 500));
  }

  @override
  void onClose() {
    scrollController.dispose();
    searchController.dispose();
    _cancelToken?.cancel();
    super.onClose();
  }

  Future<void> fetchJenisSppSpm() async {
    try {
      // Fetch all types for the dropdown (using a large limit)
      final response = await apiProvider.getJenisSppSpm(page: 1, limit: 100);
      if (response.statusCode == 200 && response.data['success'] == true) {
        final List data = response.data['data'];
        jenisSppSpmList.value = data.map((e) => JenisSppSpmModel.fromJson(e)).toList();
        
        // Set initial label if exists
        final initial = jenisSppSpmList.firstWhereOrNull((e) => e.kode == kodeJenis.value);
        if (initial != null) {
          selectedJenisLabel.value = initial.jenis;
        }
      }
    } catch (e) {
      print('Error fetching Jenis SPP/SPM for filter: $e');
    }
  }

  Future<void> fetchSyaratKelengkapan() async {
    if (isLoading.value) return;

    isLoading.value = true;
    _cancelToken?.cancel('New request');
    _cancelToken = CancelToken();

    try {
      final response = await apiProvider.getSyaratKelengkapan(
        page: currentPage.value,
        limit: limit,
        search: searchQuery.value,
        kodeJenis: kodeJenis.value,
        cancelToken: _cancelToken,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final List data = response.data['data'];
        final pagination = response.data['pagination'];

        if (currentPage.value == 1) {
          syaratList.clear();
        }

        if (data.isNotEmpty) {
          syaratList.addAll(
              data.map((e) => SyaratKelengkapanModel.fromJson(e)).toList());
        }

        totalItems.value = pagination['total_items'];
        int totalPages = pagination['total_pages'];
        hasMore.value = currentPage.value < totalPages;
      } else {
        Get.snackbar('Error', 'Gagal memuat data Syarat & Kelengkapan');
      }
    } catch (e) {
      if (e is DioException && CancelToken.isCancel(e)) {
        // Ignore cancelled requests
      } else {
        print('Error fetching Syarat & Kelengkapan: $e');
        Get.snackbar('Error', 'Terjadi kesalahan koneksi');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (!isLoading.value && hasMore.value) {
      currentPage.value++;
      await fetchSyaratKelengkapan();
    }
  }

  Future<void> onRefresh() async {
    currentPage.value = 1;
    hasMore.value = true;
    await fetchSyaratKelengkapan();
  }

  void updateSearch(String query) {
    searchQuery.value = query;
  }
  
  void updateFilter(String newKode) {
    if (kodeJenis.value != newKode) {
      kodeJenis.value = newKode;
      final selected = jenisSppSpmList.firstWhereOrNull((e) => e.kode == newKode);
      if (selected != null) {
        selectedJenisLabel.value = selected.jenis;
      }
      onRefresh();
    }
  }
}
