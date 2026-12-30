import 'package:absensi/app/data/helper/json_helper.dart';

class LoginOffline {
  String? id;
  String? nama;
  String? username;
  String? password;
  String? kodeCabang;
  String? namaCabang;
  String? nik;
  String? lat;
  String? long;
  String? foto;
  String? noTelp;
  String? level;
  String? levelUser;
  String? areaCover;
  String? visit;
  String? cekStok;
  String? idRegion;
  String? leaveBalance;
  String? createdAt;
  String? parentId;
  String? namaParent;
  String? ffb;
  String? ktp;
  String? kk;
  String? emrNo;

  LoginOffline({
    this.id,
    this.nama,
    this.username,
    this.password,
    this.kodeCabang,
    this.namaCabang,
    this.nik,
    this.lat,
    this.long,
    this.foto,
    this.noTelp,
    this.level,
    this.levelUser,
    this.areaCover,
    this.visit,
    this.cekStok,
    this.idRegion,
    this.leaveBalance,
    this.createdAt,
    this.parentId,
    this.namaParent,
    this.ffb,
    this.ktp,
    this.kk,
    this.emrNo,
  });

   LoginOffline.fromJson(Map<String, dynamic> json) {
    id = jsonNullableString(json['id']);
    nama = jsonNullableString(json['nama']);
    username = jsonNullableString(json['username']);
    password = jsonNullableString(json['password']);
    kodeCabang = jsonNullableString(json['kode_cabang']);
    namaCabang = jsonNullableString(json['nama_cabang']);
    nik = jsonNullableString(json['nik']);
    lat = jsonNullableString(json['lat']);
    long = jsonNullableString(json['long']);
    foto = jsonNullableString(json['foto']);
    noTelp = jsonNullableString(json['no_telp']);
    level = jsonNullableString(json['level']);
    levelUser = jsonNullableString(json['level_user']);
    areaCover = jsonNullableString(json['area_coverage']);
    visit = jsonNullableString(json['visit']);
    cekStok = jsonNullableString(json['cek_stok']);
    idRegion = jsonNullableString(json['id_region']);
    leaveBalance = jsonNullableString(json['leave_balance']);
    createdAt = jsonNullableString(json['created_at']);
    parentId = jsonNullableString(json['parent_id']);
    namaParent = jsonNullableString(json['nama_parent']);
    ffb = jsonNullableString(json['ffb']);
    ktp = jsonNullableString(json['ktp']);
    kk = jsonNullableString(json['kk']);
    emrNo = jsonNullableString(json['emr_no']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['nama'] = nama;
    data['username'] = username;
    data['password'] = password;
    data['kode_cabang'] = kodeCabang;
    data['nama_cabang'] = namaCabang;
    data['nik'] = nik;
    data['foto'] = foto;
    data['lat'] = lat;
    data['long'] = long;
    data['no_telp'] = noTelp;
    data['level'] = level;
    data['level_user'] = levelUser;
    data['area_coverage'] = areaCover;
    data['visit'] = visit;
    data['cek_stok'] = cekStok;
    data['id_region'] = idRegion;
    data['leave_balance'] = leaveBalance;
    data['created_at'] = createdAt;
    data['parent_id'] = parentId;
    data['nama_parent'] = namaParent;
    data['ffb'] = ffb;
    data['ktp'] = ktp;
    data['kk'] = kk;
    data['emr_no'] = emrNo;
    return data;
  }
}
