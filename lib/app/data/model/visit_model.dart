import 'package:absensi/app/data/helper/json_helper.dart';

class Visit {
  late String? id;
  late String? nama;
  late String? namaCabang;
  late String? tglVisit;
  late String? visitIn;
  late String? jamIn;
  late String? visitOut;
  late String? jamOut;
  late String? fotoIn;
  late String? fotoOut;
  late String? latIn;
  late String? longIn;
  late String? latOut;
  late String? longOut;
  late String? deviceInfo;
  late String? deviceInfo2;
  late String? isRnd;
  String? statusSync;
  bool? isLocal;

  Visit({
    this.id,
    this.nama,
    this.namaCabang,
    this.tglVisit,
    this.visitIn,
    this.jamIn,
    this.visitOut,
    this.jamOut,
    this.fotoIn,
    this.fotoOut,
    this.latIn,
    this.longIn,
    this.latOut,
    this.longOut,
    this.deviceInfo,
    this.deviceInfo2,
    this.isRnd,
    this.statusSync,
    this.isLocal,
  });

  Visit.fromJson(Map<String, dynamic> json) {
    id = jsonNullableString(json['id_user']);
    nama = jsonNullableString(json['nama']);
    namaCabang = jsonNullableString(json['nama_cabang'] ?? json['visit_in']);
    tglVisit = jsonNullableString(json['tgl_visit']);
    visitIn = jsonNullableString(json['visit_in']);
    jamIn = jsonNullableString(json['jam_in']);
    visitOut = jsonNullableString(json['visit_out']);
    jamOut = jsonNullableString(json['jam_out']);
    fotoIn = jsonNullableString(json['foto_in']);
    latIn = jsonNullableString(json['lat_in']);
    longIn = jsonNullableString(json['long_in']);
    fotoOut = jsonNullableString(json['foto_out']);
    latOut = jsonNullableString(json['lat_out']);
    longOut = jsonNullableString(json['long_out']);
    deviceInfo = jsonNullableString(json['device_info']);
    deviceInfo2 = jsonNullableString(json['device_info2']);
    isRnd = jsonNullableString(json['is_rnd']);
    statusSync = jsonNullableString(json['status_sync']);
    
  }

  Map<String, Object?> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id_user'] = id;
    data['nama'] = nama;
    // data['nama_cabang'] = namaCabang;
    data['tgl_visit'] = tglVisit;
    data['visit_in'] = visitIn;
    data['jam_in'] = jamIn;
    data['visit_out'] = visitOut;
    data['jam_out'] = jamOut;
    data['foto_in'] = fotoIn;
    data['lat_in'] = latIn;
    data['long_in'] = longIn;
    data['foto_out'] = fotoOut;
    data['lat_out'] = latOut;
    data['long_out'] = longOut;
    data['device_info'] = deviceInfo;
    data['device_info2'] = deviceInfo2;
    data['is_rnd'] = isRnd;
    return data;
  }

  Visit.fromMap(Map<String, dynamic> map) {
    id = jsonNullableString(map['id_user']);
    nama = jsonNullableString(map['nama']);
    namaCabang = jsonNullableString(map['nama_cabang'] ?? map['visit_in']);
    tglVisit = jsonNullableString(map['tgl_visit']);
    visitIn = jsonNullableString(map['visit_in']);
    jamIn = jsonNullableString(map['jam_in']);
    visitOut = jsonNullableString(map['visit_out']);
    jamOut = jsonNullableString(map['jam_out']);
    fotoIn = jsonNullableString(map['foto_in']);
    latIn = jsonNullableString(map['lat_in']);
    longIn = jsonNullableString(map['long_in']);
    fotoOut = jsonNullableString(map['foto_out']);
    latOut = jsonNullableString(map['lat_out']);
    longOut = jsonNullableString(map['long_out']);
    deviceInfo = jsonNullableString(map['device_info']);
    deviceInfo2 = jsonNullableString(map['device_info2']);
    isRnd = jsonNullableString(map['is_rnd']);
    statusSync = jsonNullableString(map['status_sync']);
  }
}
