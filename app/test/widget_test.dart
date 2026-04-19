import 'package:flutter_test/flutter_test.dart';

import 'package:get/get.dart';
import 'package:e_bayar_mobile/core/services/storage_service.dart';
import 'package:e_bayar_mobile/data/models/realisasi_filter_option_model.dart';
import 'package:e_bayar_mobile/data/providers/api_provider.dart';
import 'package:e_bayar_mobile/presentation/controllers/auth_controller.dart';
import 'package:e_bayar_mobile/presentation/controllers/realisasi_belanja_controller.dart';
import 'package:e_bayar_mobile/presentation/pages/administrator/realisasi_belanja_page.dart';

class _FakeStorageService extends StorageService {
  String? _userJson;

  @override
  String? readUser() => _userJson;

  @override
  Future<void> writeUser(String userJson) async {
    _userJson = userJson;
  }

  @override
  Future<void> removeUser() async {
    _userJson = null;
  }

  @override
  Future<void> writeToken(String token) async {}

  @override
  Future<String?> readToken() async => null;

  @override
  Future<void> removeToken() async {}

  @override
  Future<void> writeFirstOpen(bool value) async {}

  @override
  bool isFirstOpen() => false;

  @override
  Future<void> clear() async {
    _userJson = null;
  }
}

class _TestRealisasiBelanjaController extends RealisasiBelanjaController {
  @override
  Future<void> fetchFilterOptions() async {}
}

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
  });

  test('Parsing referensi belanja sesuai format contoh', () {
    ({String kdunit, String periode})? parseBelanjaReferensi(
        String? referensi) {
      final value = referensi?.trim();
      if (value == null || value.isEmpty) return null;
      final parts = value.split('.');
      if (parts.length < 4) return null;
      final kdunit = parts[1];
      final periode = parts[2];
      final kdunitValid = RegExp(r'^\d{3}$').hasMatch(kdunit);
      final periodeValid = RegExp(r'^\d{4}$').hasMatch(periode);
      if (!kdunitValid || !periodeValid) return null;
      return (kdunit: kdunit, periode: periode);
    }

    final result = parseBelanjaReferensi('DGP.262.2025.00001');
    expect(result, isNotNull);
    expect(result!.kdunit, '262');
    expect(result.periode, '2025');

    expect(parseBelanjaReferensi(null), isNull);
    expect(parseBelanjaReferensi(''), isNull);
    expect(parseBelanjaReferensi('DGP.XX.2025.00001'), isNull);
    expect(parseBelanjaReferensi('DGP.262.20A5.00001'), isNull);
    expect(parseBelanjaReferensi('DGP.262.2025'), isNull);
  });

  testWidgets('Halaman Realisasi Belanja dapat dirender', (tester) async {
    Get.put<StorageService>(_FakeStorageService());
    Get.put(ApiProvider());
    Get.put(AuthController());

    final controller = _TestRealisasiBelanjaController();
    controller.tahunOptions.assignAll([
      RealisasiFilterOptionModel(value: '2025', label: '2025'),
    ]);
    controller.periodeOptions.assignAll([
      RealisasiFilterOptionModel(value: 'Murni', label: 'Murni'),
    ]);
    controller.selectedTahun.value = '2025';
    controller.selectedPeriode.value = 'Murni';
    Get.put<RealisasiBelanjaController>(controller);

    await tester.pumpWidget(
      const GetMaterialApp(
        home: RealisasiBelanjaPage(),
      ),
    );
    await tester.pump();

    expect(find.text('Realisasi Belanja'), findsOneWidget);
    expect(find.text('Tahun'), findsOneWidget);
    expect(find.text('Periode'), findsOneWidget);
    expect(find.text('Tampilkan'), findsOneWidget);
  });
}
