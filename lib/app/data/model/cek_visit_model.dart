import 'package:absensi/app/data/helper/json_helper.dart';

class CekVisit {
  late String total;
  late String tglVisit;
  late String kodeStore;
  late String namaStore;
  String? isRnd;

  CekVisit({
    required this.total,
    required this.tglVisit,
    required this.kodeStore,
    required this.namaStore,
    this.isRnd,
  });

  CekVisit.fromJson(Map<String, dynamic> json) {
    total = jsonString(json["total"]);
    tglVisit = jsonString(json["tgl_visit"]);
    kodeStore = jsonString(json["visit_in"]);
    namaStore = jsonString(json["nama_cabang"]);
    isRnd = jsonNullableString(json["is_rnd"]);
  }
}
