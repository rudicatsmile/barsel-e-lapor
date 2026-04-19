class KegiatanModel {
  final int no;
  final String id;
  final String kode;
  final String kegiatan;
  final String subUnit;
  final String program;

  KegiatanModel({
    required this.no,
    required this.id,
    required this.kode,
    required this.kegiatan,
    required this.subUnit,
    required this.program,
  });

  factory KegiatanModel.fromJson(Map<String, dynamic> json) {
    return KegiatanModel(
      no: json['no'] ?? 0,
      id: json['id']?.toString() ?? '',
      kode: json['kode'] ?? '',
      kegiatan: json['kegiatan'] ?? '',
      subUnit: json['sub_unit'] ?? '',
      program: json['program'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'no': no,
      'id': id,
      'kode': kode,
      'kegiatan': kegiatan,
      'sub_unit': subUnit,
      'program': program,
    };
  }
}
