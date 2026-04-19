import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/models/kegiatan_model.dart';
import '../../data/models/program_model.dart';
import '../../data/providers/api_provider.dart';

class KegiatanController extends GetxController {
  final ApiProvider apiProvider;
  
  KegiatanController({required this.apiProvider});

  var kegiatanList = <KegiatanModel>[].obs;
  var isLoading = false.obs;
  var currentPage = 1.obs;
  var totalPages = 1.obs;
  var limit = 20;
  var searchQuery = ''.obs;
  var selectedShowEntries = 100.obs;
  
  // User Unit
  var userUnitCode = ''.obs;
  var userUnitName = ''.obs;
  
  // Selected Program Filter
  var selectedProgramCode = ''.obs;
  var selectedProgramName = ''.obs;
  
  // For Program Selection
  var availablePrograms = <ProgramModel>[].obs;
  var isLoadingPrograms = false.obs;
  
  final ScrollController scrollController = ScrollController();
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _loadUserProfile();
    // Fetch initial data - default to all or empty? 
    // Web defaults to empty program filter usually, but screenshot shows one selected.
    // We'll start with empty program filter (fetch all) or maybe fetch programs first.
    fetchKegiatan();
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
        }
      }
    } catch (e) {
      print('Error loading user profile: $e');
    }
  }

  Future<void> fetchKegiatan({bool refresh = false}) async {
    if (refresh) {
      currentPage.value = 1;
      kegiatanList.clear();
    }
    
    isLoading.value = true;
    try {
      final response = await apiProvider.getKegiatan(
        page: currentPage.value,
        limit: selectedShowEntries.value,
        search: searchQuery.value,
        kdprogram: selectedProgramCode.value == '0.00.00' ? '' : selectedProgramCode.value,
      );
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        final newKegiatan = data.map((json) => KegiatanModel.fromJson(json)).toList();
        
        if (refresh) {
          kegiatanList.assignAll(newKegiatan);
        } else {
          kegiatanList.addAll(newKegiatan);
        }
        
        final pagination = response.data['pagination'];
        totalPages.value = pagination['total_pages'];
      } else {
        Get.snackbar('Error', 'Failed to load data: ${response.data['message']}');
      }
    } catch (e) {
      print('Error fetching kegiatan: $e');
      Get.snackbar('Error', 'Failed to connect to server');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Fetch programs for the selection dialog
  Future<void> fetchProgramsForSelection() async {
    isLoadingPrograms.value = true;
    try {
      // Fetch all programs (limit 1000 or search)
      final response = await apiProvider.getPrograms(
        page: 1,
        limit: 1000, 
      );
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        final List<dynamic> data = response.data['data'];
        availablePrograms.value = data.map((json) => ProgramModel.fromJson(json)).toList();
        
        // Add "SEMUA PROGRAM" option if needed, or handle it in UI
        availablePrograms.insert(0, ProgramModel(
            no: 0, 
            id: '0', 
            kode: '0.00.00', 
            unitSipd: '', 
            program: 'SEMUA PROGRAM', 
            subProgram: ''
        ));
      }
    } catch (e) {
      print('Error fetching programs: $e');
    } finally {
      isLoadingPrograms.value = false;
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
  }
  
  void submitSearch() {
    fetchKegiatan(refresh: true);
  }
  
  void updateShowEntries(int value) {
    selectedShowEntries.value = value;
    fetchKegiatan(refresh: true);
  }
  
  void selectProgram(ProgramModel program) {
    selectedProgramCode.value = program.kode;
    selectedProgramName.value = program.program;
    fetchKegiatan(refresh: true);
  }
}
