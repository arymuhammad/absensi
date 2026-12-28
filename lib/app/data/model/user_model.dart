import 'package:absensi/app/data/helper/json_helper.dart';

class User {
  String? id;
  String? username;
  String? password;
  String? nama;
  String? noTelp;
  String? kodeCabang;
  String? level;
  String? namaLevel;
  String? foto;
  bool? isActive;

  User({
    this.id,
    this.username,
    this.password,
    this.nama,
    this.noTelp,
    this.kodeCabang,
    this.level,
    this.namaLevel,
    this.foto,
    this.isActive,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = jsonString(json['id']);
    username = jsonString(json['username']);
    password = jsonString(json['password']);
    nama = jsonString(json['nama']);
    noTelp = jsonString(json['no_telp']);
    kodeCabang = jsonString(json['kode_cabang']);
    level = jsonString(json['level']);
    namaLevel = jsonString(json['nama_level']);
    foto = jsonString(json['foto']);

    isActive = jsonBool(json['active']);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'nama': nama,
      'no_telp': noTelp,
      'kode_cabang': kodeCabang,
      'level': level,
      'nama_level': namaLevel,
      'foto': foto,
      'active': isActive == true ? 1 : 0,
    };
  }
}
