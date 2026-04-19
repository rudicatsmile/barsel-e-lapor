class UnitKerjaModel {
  final String id;
  final String kode;
  final String kodeSipd;
  final String deskripsi;

  UnitKerjaModel({
    required this.id,
    required this.kode,
    required this.kodeSipd,
    required this.deskripsi,
  });

  factory UnitKerjaModel.fromJson(Map<String, dynamic> json) {
    return UnitKerjaModel(
      id: json['id']?.toString() ?? '',
      kode: json['kode']?.toString() ?? '',
      kodeSipd: json['kode_sipd']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kode': kode,
      'kode_sipd': kodeSipd,
      'deskripsi': deskripsi,
    };
  }
}
