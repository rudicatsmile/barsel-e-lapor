class RealisasiApbdModel {
  final int no;
  final String kodeUnit;
  final String namaUnit;
  final double apbd;
  final String apbdFormatted;
  final double unitTotal;
  final String unitTotalFormatted;

  double get percentage {
    if (apbd == 0) return 0.0;
    return (unitTotal / apbd) * 100;
  }

  RealisasiApbdModel({
    required this.no,
    required this.kodeUnit,
    required this.namaUnit,
    required this.apbd,
    required this.apbdFormatted,
    required this.unitTotal,
    required this.unitTotalFormatted,
  });

  factory RealisasiApbdModel.fromJson(Map<String, dynamic> json) {
    return RealisasiApbdModel(
      no: int.tryParse(json['no']?.toString() ?? '') ?? 0,
      kodeUnit: json['kode_unit']?.toString() ?? '',
      namaUnit: json['nama_unit']?.toString() ?? '',
      apbd: double.tryParse(json['apbd']?.toString() ?? '') ?? 0,
      apbdFormatted: json['apbd_formatted']?.toString() ?? '0',
      unitTotal: double.tryParse(json['unit_total']?.toString() ?? '') ?? 0,
      unitTotalFormatted: json['unit_total_formatted']?.toString() ?? '0',
    );
  }
}
