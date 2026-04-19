class ProgramModel {
  final int no;
  final String id;
  final String kode;
  final String unitSipd;
  final String program;
  final String subProgram;

  ProgramModel({
    required this.no,
    required this.id,
    required this.kode,
    required this.unitSipd,
    required this.program,
    required this.subProgram,
  });

  factory ProgramModel.fromJson(Map<String, dynamic> json) {
    return ProgramModel(
      no: json['no'] ?? 0,
      id: json['id']?.toString() ?? '',
      kode: json['kode'] ?? '',
      unitSipd: json['unit_sipd'] ?? '',
      program: json['program'] ?? '',
      subProgram: json['sub_program'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'no': no,
      'id': id,
      'kode': kode,
      'unit_sipd': unitSipd,
      'program': program,
      'sub_program': subProgram,
    };
  }
}
