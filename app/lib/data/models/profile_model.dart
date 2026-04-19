class ProfileModel {
  final UserModel? user;
  final SkpdModel? skpd;

  ProfileModel({this.user, this.skpd});

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      skpd: json['skpd'] != null ? SkpdModel.fromJson(json['skpd']) : null,
    );
  }
}

class UserModel {
  final String? id;
  final String? username;
  final String? nama;
  final String? kdunit;
  final String? role;

  UserModel({this.id, this.username, this.nama, this.kdunit, this.role});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString(),
      username: json['username'],
      nama: json['nama'],
      kdunit: json['kdunit'],
      role: json['role']?.toString(),
    );
  }
}

class SkpdModel {
  final String? kode;
  final String? kodesipd;
  final String? deskripsi;
  final String? nmKepala;
  final String? nipKepala;
  final String? jbtKepala;
  final String? pktKepala;
  final String? nmBendahara;
  final String? nipBendahara;
  final String? jbtBendahara;
  final String? pktBendahara;
  final String? nmPpk;
  final String? nipPpk;
  final String? jbtPpk;
  final String? pktPpk;
  final String? noTelponA;
  final String? noTelponB;
  final String? alamat;

  SkpdModel({
    this.kode,
    this.kodesipd,
    this.deskripsi,
    this.nmKepala,
    this.nipKepala,
    this.jbtKepala,
    this.pktKepala,
    this.nmBendahara,
    this.nipBendahara,
    this.jbtBendahara,
    this.pktBendahara,
    this.nmPpk,
    this.nipPpk,
    this.jbtPpk,
    this.pktPpk,
    this.noTelponA,
    this.noTelponB,
    this.alamat,
  });

  factory SkpdModel.fromJson(Map<String, dynamic> json) {
    return SkpdModel(
      kode: json['kode'],
      kodesipd: json['kodesipd'],
      deskripsi: json['deskripsi'],
      nmKepala: json['nm_kepala'],
      nipKepala: json['nip_kepala'],
      jbtKepala: json['jbt_kepala'],
      pktKepala: json['pkt_kepala'],
      nmBendahara: json['nm_bendahara'],
      nipBendahara: json['nip_bendahara'],
      jbtBendahara: json['jbt_bendahara'],
      pktBendahara: json['pkt_bendahara'],
      nmPpk: json['nm_ppk'],
      nipPpk: json['nip_ppk'],
      jbtPpk: json['jbt_ppk'],
      pktPpk: json['pkt_ppk'],
      noTelponA: json['notelpona'],
      noTelponB: json['notelponb'],
      alamat: json['alamat'],
    );
  }
}
