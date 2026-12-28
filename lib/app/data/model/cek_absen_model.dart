import 'package:absensi/app/data/helper/json_helper.dart';

class CekAbsen {
  String? total;
  String? tanggalMasuk;
  String? tanggalPulang;
  String? idShift;

  CekAbsen({this.total, this.tanggalMasuk, this.tanggalPulang});
  CekAbsen.fromJson(Map<String, dynamic> json) {
    total = jsonNullableString(json['total']);
    tanggalMasuk = jsonNullableString(json['tanggal_masuk']);
    tanggalPulang = jsonNullableString(json['tanggal_pulang']);
    idShift = jsonNullableString(json['id_shift']);
  }
}
