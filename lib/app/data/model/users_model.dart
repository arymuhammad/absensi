import 'package:absensi/app/data/helper/json_helper.dart';

class Users {
  String? id;
  String? nama;
  String? nik;
  String? notelp;
  String? foto;
  String? cabang;
  String? levelUser;

  Users(
      {this.id,
      this.nama,
      this.nik,
      this.notelp,
      this.foto,
      this.cabang,
      this.levelUser});
  Users.fromJson(Map<String, dynamic> json) {
    id = jsonNullableString(json['id']);
    nama = jsonNullableString(json['nama']);
    nik = jsonString(json['nik']??'');
    notelp = jsonNullableString(json['no_telp']);
    foto = jsonString(json['foto']??'');
    cabang = jsonNullableString(json['nama_cabang']);
    levelUser = jsonNullableString(json['level_user']);
  }
}
