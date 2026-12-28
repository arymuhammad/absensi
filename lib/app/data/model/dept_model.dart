import 'package:absensi/app/data/helper/json_helper.dart';

class Dept {
  late String id;
  late String nama;
  late String visit;

  Dept({required this.id, required this.nama, required this.visit});
  Dept.fromJson(Map<String, dynamic> json) {
    id = jsonString(json['id']);
    nama = jsonString(json['nama']);
    visit = jsonString(json['visit']);
  }
}
