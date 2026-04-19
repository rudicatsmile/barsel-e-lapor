class UserModel {
  final String idt;
  final String username;
  final String nama;
  final String admtype;
  final String kdunit;
  final String active;

  UserModel({
    required this.idt,
    required this.username,
    required this.nama,
    required this.admtype,
    required this.kdunit,
    required this.active,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      idt: json['idt']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      nama: json['nama']?.toString() ?? '',
      admtype: json['admtype']?.toString() ?? '',
      kdunit: json['kdunit']?.toString() ?? '',
      active: json['active']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idt': idt,
      'username': username,
      'nama': nama,
      'admtype': admtype,
      'kdunit': kdunit,
      'active': active,
    };
  }
}
