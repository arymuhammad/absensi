import 'package:absensi/app/data/helper/json_helper.dart';

class Level {
  String? id;
  String? namaLevel;
  String? visit;
  String? cekStok;

  Level({
    this.id,
    this.namaLevel,
    this.visit,
    this.cekStok,
  });

  Level.fromJson(Map<String, dynamic> json) {
    id = jsonString(json['id']);
    namaLevel = jsonString(json['nama']);
    visit = jsonString(json['visit']);
    cekStok = jsonString(json['cek_stok']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};

    data['id'] = id;
    data['nama'] = namaLevel;
    data['visit'] = visit;
    data['cek_stok'] = cekStok;

    return data;
  }
}
