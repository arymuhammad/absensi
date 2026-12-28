import 'package:absensi/app/data/helper/json_helper.dart';

class CekUser {
  String? id;
  String? username;
  String? password;
  String? nama;
  String? notelp;
  String? kodeCabang;
  String? level;
  String? foto;

  CekUser(
      {this.id,
      this.username,
      this.password,
      this.nama,
      this.notelp,
      this.kodeCabang,
      this.level,
      this.foto});
  CekUser.fromJson(Map<String, dynamic> json) {
    id = jsonNullableString(json['id']);
    username = jsonNullableString(json['username']);
    password = jsonNullableString(json['password']);
    nama = jsonNullableString(json['nama']);
    notelp = jsonNullableString(json['no_telp']);
    kodeCabang = jsonNullableString(json['kode_cabang']);
    level = jsonNullableString(json['level']);
    foto = jsonNullableString(json['foto']);
  }
}
