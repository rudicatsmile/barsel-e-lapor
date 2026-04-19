import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import '../../data/models/jenis_spp_spm_model.dart';
import '../../data/providers/api_provider.dart';

class JenisSppSpmController extends GetxController {
  final ApiProvider apiProvider = Get.find<ApiProvider>();

  var isLoading = false.obs;
  var jenisList = <JenisSppSpmModel>[].obs;
  
  // Pagination
  var currentPage = 1.obs;
  var limit = 20;
  var hasMore = true.obs;
  var totalItems = 0.obs;

  // Search
  final searchController = TextEditingController();
  var searchQuery = ''.obs;
  CancelToken? _cancelToken;

  final ScrollController scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    fetchJenisSppSpm();
    
    // Setup scroll listener for infinite loading
    scrollController.addListener(() {
      if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
        if (hasMore.value && !isLoading.value) {
          loadMore();
        }
      }
    });

    // Debounce search
    debounce(searchQuery, (_) {
      currentPage.value = 1;
      jenisList.clear();
      hasMore.value = true;
      fetchJenisSppSpm();
    }, time: const Duration(milliseconds: 500));
  }

  @override
  void onClose() {
    searchController.dispose();
    scrollController.dispose();
    _cancelToken?.cancel();
    super.onClose();
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
  }

  Future<void> fetchJenisSppSpm() async {
    if (isLoading.value) return;

    isLoading.value = true;
    _cancelToken?.cancel('New request');
    _cancelToken = CancelToken();

    try {
      final response = await apiProvider.getJenisSppSpm(
        page: currentPage.value,
        limit: limit,
        search: searchQuery.value,
        cancelToken: _cancelToken,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final List data = response.data['data'];
        final pagination = response.data['pagination'];

        if (currentPage.value == 1) {
          jenisList.clear();
        }

        if (data.isNotEmpty) {
          jenisList.addAll(data.map((e) => JenisSppSpmModel.fromJson(e)).toList());
        }

        totalItems.value = pagination['total_items'];
        int totalPages = pagination['total_pages'];
        
        hasMore.value = currentPage.value < totalPages;
      } else {
        Get.snackbar('Error', 'Gagal memuat data Jenis SPP/SPM');
      }
    } catch (e) {
      if (e is DioException && CancelToken.isCancel(e)) {
        // Ignore cancelled requests
      } else {
        print('Error fetching Jenis SPP/SPM: $e');
        Get.snackbar('Error', 'Terjadi kesalahan koneksi');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onRefresh() async {
    currentPage.value = 1;
    hasMore.value = true;
    await fetchJenisSppSpm();
  }

  Future<void> loadMore() async {
    if (!isLoading.value && hasMore.value) {
      currentPage.value++;
      await fetchJenisSppSpm();
    }
  }
}
