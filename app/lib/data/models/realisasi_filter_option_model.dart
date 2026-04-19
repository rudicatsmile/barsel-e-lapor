class RealisasiFilterOptionModel {
  final String value;
  final String label;

  RealisasiFilterOptionModel({
    required this.value,
    required this.label,
  });

  factory RealisasiFilterOptionModel.fromJson(Map<String, dynamic> json) {
    return RealisasiFilterOptionModel(
      value: json['value']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
    );
  }
}
