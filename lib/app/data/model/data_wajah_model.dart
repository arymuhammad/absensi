import 'package:absensi/app/data/helper/json_helper.dart';

class DataWajah {
  String? id;
  String? nama;
  String? dataWajah;

  DataWajah({this.id, this.nama, this.dataWajah});
  DataWajah.fromJson(Map<String, dynamic> json) {
    id = jsonNullableString(json['id']);
    nama = jsonNullableString(json['nama']);
    dataWajah = jsonString(json['data_wajah']??'');
  }
}
