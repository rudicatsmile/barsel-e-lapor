class JenisSppSpmModel {
  final String id;
  final String kode;
  final String jenis;
  final String kelompok;

  JenisSppSpmModel({
    required this.id,
    required this.kode,
    required this.jenis,
    required this.kelompok,
  });

  factory JenisSppSpmModel.fromJson(Map<String, dynamic> json) {
    return JenisSppSpmModel(
      id: json['id']?.toString() ?? '',
      kode: json['kode']?.toString() ?? '',
      jenis: json['jenis']?.toString() ?? '',
      kelompok: json['kelompok']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kode': kode,
      'jenis': jenis,
      'kelompok': kelompok,
    };
  }
}
