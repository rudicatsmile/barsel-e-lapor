import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_bayar_mobile/data/models/realisasi_apbd_detail_model.dart';

void main() {
  group('calculateProsentaseRealisasi', () {
    test('mengembalikan 0 jika pagu 0', () {
      final result = RealisasiApbdDetailModel.calculateProsentaseRealisasi(
        realisasi: 100,
        paguAnggaran: 0,
      );
      expect(result, 0);
    });

    test('mengembalikan 0 jika pagu negatif', () {
      final result = RealisasiApbdDetailModel.calculateProsentaseRealisasi(
        realisasi: 100,
        paguAnggaran: -50,
      );
      expect(result, 0);
    });

    test('menghitung prosentase dengan benar', () {
      final result = RealisasiApbdDetailModel.calculateProsentaseRealisasi(
        realisasi: 75,
        paguAnggaran: 100,
      );
      expect(result, 75);
    });

    test('menghasilkan nilai desimal saat perlu', () {
      final result = RealisasiApbdDetailModel.calculateProsentaseRealisasi(
        realisasi: 1,
        paguAnggaran: 3,
      );
      expect(result, closeTo(33.3333, 0.0001));
    });
  });

  group('formatPersentase', () {
    test('selalu 2 desimal dan suffix %', () {
      expect(RealisasiApbdDetailModel.formatPersentase(1), '1.00%');
      expect(RealisasiApbdDetailModel.formatPersentase(12.3456), '12.35%');
    });
  });

  group('RealisasiApbdDetailModel.fromJson', () {
    test('membaca nmrekening dan flag valid dari API', () {
      final model = RealisasiApbdDetailModel.fromJson({
        'kdrekening': '5.1.02',
        'nmrekening': 'BELANJA PEGAWAI',
        'is_valid': 1,
        'jumlah': 1000,
        'jumlah_formatted': '1.000,00',
        'realisasi': 500,
        'realisasi_formatted': '500,00',
        'prosentase_realisasi': 50.0,
      });

      expect(model.kdrekening, '5.1.02');
      expect(model.nmrekening, 'BELANJA PEGAWAI');
      expect(model.isValidKdrekening, true);
      expect(model.jumlahFormatted, '1.000,00');
      expect(model.realisasiFormatted, '500,00');
    });

    test('menganggap tidak valid jika nmrekening kosong', () {
      final model = RealisasiApbdDetailModel.fromJson({
        'kdrekening': '5.1.99',
        'nmrekening': '',
        'is_valid': 0,
        'jumlah': 1000,
        'jumlah_formatted': '1.000,00',
        'realisasi': 0,
        'realisasi_formatted': '0,00',
      });

      expect(model.isValidKdrekening, false);
    });
  });

  testWidgets('layout label-nilai horizontal tidak overflow untuk angka panjang',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const paguText = '123.456.789.012.345,00';
    const realisasiText = '987.654.321.098.765,00';
    const pctText = '99.99%';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 92, child: Text('Pagu')),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        paguText,
                        textAlign: TextAlign.right,
                        softWrap: true,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 92, child: Text('Realisasi')),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        realisasiText,
                        textAlign: TextAlign.right,
                        softWrap: true,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 92, child: Text('Persentase')),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        pctText,
                        textAlign: TextAlign.right,
                        softWrap: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text(paguText), findsOneWidget);
    expect(find.text(realisasiText), findsOneWidget);
    expect(find.text(pctText), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
