import 'package:absensi/app/data/helper/json_helper.dart';

class Login {
  bool? success;
  Data? data;
  String? message;

  Login({this.success, this.data, this.message});

  Login.fromJson(Map<String, dynamic> json) {
    success = jsonBool(json['success']);
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
    message = jsonNullableString(json['message']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['message'] = message;
    return data;
  }
}

class Data {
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
  String? ktp;
  String? ffb;
  String? kk;
  String? npwp;
  String? vaksin;
  String? sertifikat;
  String? emrName;
  String? emrNo;

  Data({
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
    this.ktp,
    this.ffb,
    this.kk,
    this.npwp,
    this.vaksin,
    this.sertifikat,
    this.emrName,
    this.emrNo,
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = jsonString(json['id']);
    nama = jsonString(json['nama']);
    username = jsonString(json['username']);
    password = jsonString(json['password']);
    kodeCabang = jsonString(json['kode_cabang']);
    namaCabang = jsonString(json['nama_cabang']);
    nik = jsonString(json['nik']);
    lat = jsonString(json['lat']);
    long = jsonString(json['long']);
    foto = jsonString(json['foto']);
    noTelp = jsonString(json['no_telp']);
    level = jsonString(json['level']);
    levelUser = jsonString(json['level_user']);
    areaCover = jsonString(json['area_coverage']);
    visit = jsonString(json['visit']);
    cekStok = jsonString(json['cek_stok']);
    idRegion = jsonString(json['id_region']);
    leaveBalance = jsonString(json['leave_balance']);
    createdAt = jsonString(json['created_at']);
    parentId = jsonString(json['parent_id']);
    namaParent = jsonString(json['nama_parent']);
    ktp = jsonString(json['ktp']);
    ffb = jsonString(json['ffb']);
    kk = jsonString(json['kk']);
    npwp = jsonString(json['npwp']);
    vaksin = jsonString(json['vaksin']);
    sertifikat = jsonString(json['sertifikat']);
    emrName = jsonString(json['emr_name']);
    emrNo = jsonString(json['emr_no']);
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
    data['ktp'] = ktp;
    data['ffb'] = ffb;
    data['kk'] = kk;
    data['npwp'] = npwp;
    data['vaksin'] = vaksin;
    data['sertifikat'] = sertifikat;
    data['emr_name'] = emrName;
    data['emr_no'] = emrNo;
    return data;
  }
}
