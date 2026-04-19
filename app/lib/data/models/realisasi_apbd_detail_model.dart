class RealisasiApbdDetailModel {
  final String kdrekening;
  final String nmrekening;
  final bool isValidKdrekening;
  final double jumlah;
  final String jumlahFormatted;
  final double realisasi;
  final String realisasiFormatted;
  final double prosentaseRealisasi;

  RealisasiApbdDetailModel({
    required this.kdrekening,
    required this.nmrekening,
    required this.isValidKdrekening,
    required this.jumlah,
    required this.jumlahFormatted,
    required this.realisasi,
    required this.realisasiFormatted,
    required this.prosentaseRealisasi,
  });

  static double calculateProsentaseRealisasi({
    required double realisasi,
    required double paguAnggaran,
  }) {
    if (paguAnggaran <= 0) return 0;
    return (realisasi / paguAnggaran) * 100;
  }

  static String formatPersentase(double prosentase) {
    return '${prosentase.toStringAsFixed(2)}%';
  }

  factory RealisasiApbdDetailModel.fromJson(Map<String, dynamic> json) {
    final jumlahRaw = json['jumlah'];
    final realisasiRaw = json['realisasi'];
    final prosentaseRaw = json['prosentase_realisasi'] ?? json['prosentase'];
    final isValidRaw = json['is_valid'];

    final jumlah = (jumlahRaw is int)
        ? jumlahRaw.toDouble()
        : (jumlahRaw as double? ?? 0.0);

    final realisasi = (realisasiRaw is int)
        ? realisasiRaw.toDouble()
        : (realisasiRaw as double? ?? 0.0);

    final prosentaseRealisasi = (prosentaseRaw is int)
        ? prosentaseRaw.toDouble()
        : (prosentaseRaw as double?) ??
            calculateProsentaseRealisasi(
              realisasi: realisasi,
              paguAnggaran: jumlah,
            );

    final nmrekening = json['nmrekening']?.toString() ?? '';
    final isValidKdrekening = (isValidRaw is bool)
        ? isValidRaw
        : (isValidRaw is num)
            ? isValidRaw != 0
            : nmrekening.isNotEmpty;

    return RealisasiApbdDetailModel(
      kdrekening: json['kdrekening'] ?? '',
      nmrekening: nmrekening,
      isValidKdrekening: isValidKdrekening,
      jumlah: jumlah,
      jumlahFormatted: json['jumlah_formatted'] ?? '',
      realisasi: realisasi,
      realisasiFormatted: json['realisasi_formatted'] ?? '',
      prosentaseRealisasi: prosentaseRealisasi,
    );
  }
}
