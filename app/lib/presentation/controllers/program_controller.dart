import 'dart:async';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/models/program_model.dart';
import '../../data/providers/api_provider.dart';

class ProgramController extends GetxController {
  final ApiProvider apiProvider;

  ProgramController({required this.apiProvider});

  var programs = <ProgramModel>[].obs;
  var isLoading = false.obs;
  var currentPage = 1.obs;
  var totalPages = 1.obs;
  var limit = 20;
  var searchQuery = ''.obs;
  var selectedShowEntries = 100.obs; // Default from web screenshot

  // For UI display
  var userUnitCode = ''.obs;
  var userUnitName = ''.obs;

  // Unit Selection
  var selectedUnit = Rxn<Map<String, dynamic>>();
  var isUnitLoading = false.obs;

  CancelToken? _cancelToken;
  Timer? _debounceTimer;

  final ScrollController scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _loadUserProfile();
    // fetchPrograms will be called after profile load to ensure unit is set
  }

  @override
  void onClose() {
    scrollController.dispose();
    searchController.dispose();
    super.onClose();
  }

  void _loadUserProfile() async {
    try {
      final response = await apiProvider.getProfile();
      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        if (data['skpd'] != null) {
          final skpd = data['skpd'];
          userUnitCode.value = skpd['kode'] ?? '';
          userUnitName.value = skpd['deskripsi'] ?? '';

          // Set initial selected unit
          selectedUnit.value = {
            'kode': skpd['kode'],
            'deskripsi': skpd['deskripsi']
          };
        }
      }
    } catch (e) {
      print('Error loading user profile: $e');
    } finally {
      // Fetch programs after setting initial unit
      fetchPrograms();
    }
  }

  Future<List<Map<String, dynamic>>> searchUnits(String query) async {
    // Cancel previous request if any
    _cancelToken?.cancel('New search query');

    // Create new token for this request
    final token = CancelToken();
    _cancelToken = token;

    isUnitLoading.value = true;
    try {
      final response = await apiProvider.getUnits(
        search: query,
        cancelToken: token,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return List<Map<String, dynamic>>.from(response.data['data']);
      }
      return [];
    } catch (e) {
      if (e is DioException && CancelToken.isCancel(e)) {
        // Request cancelled, rethrow or return empty?
        // If we return empty, DropdownSearch might show empty.
        // But since it's cancelled, a new request is likely active.
        // It's better to return empty list or throw.
        return [];
      }
      print('Error searching units: $e');
      return [];
    } finally {
      // Only turn off loading if this is the active request
      if (token == _cancelToken) {
        isUnitLoading.value = false;
      }
    }
  }

  void onUnitSelected(Map<String, dynamic> unit) {
    selectedUnit.value = unit;
    userUnitCode.value = unit['kode'];
    userUnitName.value = unit['deskripsi'];
    fetchPrograms(refresh: true);
  }

  Future<void> fetchPrograms({bool refresh = false}) async {
    if (refresh) {
      currentPage.value = 1;
      programs.clear();
    }

    isLoading.value = true;
    try {
      final response = await apiProvider.getPrograms(
        page: currentPage.value,
        limit: selectedShowEntries.value,
        search: searchQuery.value,
        kdunit: selectedUnit.value?['kode'],
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        final newPrograms =
            data.map((json) => ProgramModel.fromJson(json)).toList();

        if (refresh) {
          programs.assignAll(newPrograms);
        } else {
          programs.addAll(newPrograms);
        }

        final pagination = response.data['pagination'];
        totalPages.value = pagination['total_pages'];
      } else {
        Get.snackbar(
            'Error', 'Failed to load data: ${response.data['message']}');
      }
    } catch (e) {
      print('Error fetching programs: $e');
      Get.snackbar('Error', 'Failed to connect to server');
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
  }

  void submitSearch() {
    fetchPrograms(refresh: true);
  }

  void updateShowEntries(int value) {
    selectedShowEntries.value = value;
    fetchPrograms(refresh: true);
  }
}
