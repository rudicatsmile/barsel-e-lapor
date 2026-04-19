class SyaratKelengkapanModel {
  final String id;
  final String kode;
  final String deskripsi;

  SyaratKelengkapanModel({
    required this.id,
    required this.kode,
    required this.deskripsi,
  });

  factory SyaratKelengkapanModel.fromJson(Map<String, dynamic> json) {
    return SyaratKelengkapanModel(
      id: json['id']?.toString() ?? '',
      kode: json['kode']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kode': kode,
      'deskripsi': deskripsi,
    };
  }
}
