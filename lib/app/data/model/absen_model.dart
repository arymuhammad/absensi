import 'package:absensi/app/data/helper/json_helper.dart';

class Absen {
  String? idUser;
  String? tanggalMasuk;
  String? tanggalPulang;
  String? nama;
  String? namaCabang;
  String? kodeCabang;
  String? idShift;
  String? jamMasuk;
  String? jamPulang;
  String? jamAbsenMasuk;
  String? jamAbsenPulang;
  String? fotoMasuk;
  String? fotoPulang;
  String? latMasuk;
  String? longMasuk;
  String? latPulang;
  String? longPulang;
  String? namaShift;
  String? devInfo;
  String? devInfo2;
  String? statusSync;
  bool? isLocal;

  Absen({
    this.idUser,
    this.tanggalMasuk,
    this.tanggalPulang,
    this.nama,
    this.namaCabang,
    this.kodeCabang,
    this.idShift,
    this.jamMasuk,
    this.jamPulang,
    this.jamAbsenMasuk,
    this.jamAbsenPulang,
    this.fotoMasuk,
    this.fotoPulang,
    this.latMasuk,
    this.longMasuk,
    this.latPulang,
    this.longPulang,
    this.namaShift,
    this.devInfo,
    this.devInfo2,
    this.statusSync,
    this.isLocal,
  });

  Absen.fromJson(Map<String, dynamic> json) {
    idUser = jsonString(json['id_user']);
    tanggalMasuk = jsonString(json['tanggal_masuk']);
    tanggalPulang = jsonNullableString(json['tanggal_pulang']);
    nama = jsonString(json['nama']);
    namaCabang = jsonNullableString(json['nama_cabang']);
    kodeCabang = jsonString(json['kode_cabang']);
    idShift = jsonNullableString(json['id_shift']);
    jamMasuk = jsonNullableString(json['jam_masuk']);
    jamPulang = jsonNullableString(json['jam_pulang']);
    jamAbsenMasuk = jsonNullableString(json['jam_absen_masuk']);
    jamAbsenPulang = jsonNullableString(json['jam_absen_pulang']);
    fotoMasuk = jsonNullableString(json['foto_masuk']);
    fotoPulang = jsonNullableString(json['foto_pulang']);
    latMasuk = jsonNullableString(json['lat_masuk']);
    longMasuk = jsonNullableString(json['long_masuk']);
    latPulang = jsonNullableString(json['lat_pulang']);
    longPulang = jsonNullableString(json['long_pulang']);
    namaShift = jsonNullableString(json['nama_shift']);
    devInfo = jsonNullableString(json['device_info']);
    devInfo2 = jsonNullableString(json['device_info2']);
    statusSync = jsonNullableString(json['status_sync']);

    isLocal = json['isLocal'] is bool ? json['isLocal'] as bool : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};

    data['id_user'] = idUser;
    data['tanggal_masuk'] = tanggalMasuk;
    data['tanggal_pulang'] = tanggalPulang;
    data['nama'] = nama;

    // data['nama_cabang'] = namaCabang;
    data['kode_cabang'] = kodeCabang;

    if (idShift == null ||
        idShift == '' ||
        idShift == '0' ||
        idShift == 'null') {
      throw Exception("Invalid id_shift");
    }

    data['id_shift'] = idShift;
    data['jam_masuk'] = jamMasuk;
    data['jam_pulang'] = jamPulang;
    data['jam_absen_masuk'] = jamAbsenMasuk;
    data['jam_absen_pulang'] = jamAbsenPulang;
    data['foto_masuk'] = fotoMasuk;
    data['foto_pulang'] = fotoPulang;
    data['lat_masuk'] = latMasuk;
    data['long_masuk'] = longMasuk;
    data['lat_pulang'] = latPulang;
    data['long_pulang'] = longPulang;

    // data['nama_shift'] = namaShift;
    data['device_info'] = devInfo;
    data['device_info2'] = devInfo2;
    data['status_sync'] = statusSync;

    return data;
  }
}
