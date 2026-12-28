import 'package:absensi/app/data/helper/json_helper.dart';

class ReqApp {
  late String id;
  late String idUser;
  late String nama;
  late String namaCabang;
  late String tglMasuk;

  String? tglPulang;
  String? idShift;
  String? jamMasuk;
  String? jamPulang;
  String? jamAbsenMasuk;
  String? jamAbsenPulang;
  String? fotoMasuk;
  String? fotoPulang;
  String? latOut;
  String? longOut;
  String? devInfo;
  String? status;
  String? statusExcep;
  String? acc1;
  String? acc2;
  String? acc3;
  String? acc4;
  String? keterangan;
  String? alasan;
  String? namaShift;
  String? isRead;
  String? entryAt;

  ReqApp({
    required this.id,
    required this.idUser,
    required this.nama,
    required this.namaCabang,
    required this.tglMasuk,
    this.tglPulang,
    this.idShift,
    this.jamMasuk,
    this.jamPulang,
    this.jamAbsenMasuk,
    this.jamAbsenPulang,
    this.fotoMasuk,
    this.fotoPulang,
    this.latOut,
    this.longOut,
    this.devInfo,
    this.status,
    this.statusExcep,
    this.acc1,
    this.acc2,
    this.acc3,
    this.acc4,
    this.keterangan,
    this.alasan,
    this.namaShift,
    this.isRead,
    this.entryAt,
  });

  ReqApp.fromJson(Map<String, dynamic> json) {
    id = jsonString(json['id']);
    idUser = jsonString(json['id_user']);
    nama = jsonString(json['nama']);
    namaCabang = jsonString(json['nama_cabang']);
    tglMasuk = jsonString(json['tgl_masuk']);

    tglPulang = jsonString(json['tgl_pulang']);
    idShift = jsonString(json['id_shift']);
    jamMasuk = jsonString(json['jam_masuk']);
    jamPulang = jsonString(json['jam_pulang']);
    jamAbsenMasuk = jsonString(json['jam_absen_masuk']);
    jamAbsenPulang = jsonString(json['jam_absen_pulang']);
    fotoMasuk = jsonString(json['foto_masuk']);
    fotoPulang = jsonString(json['foto_pulang']);
    status = jsonString(json['status']);
    statusExcep = jsonString(json['status_excep']);
    latOut = jsonString(json['lat_out']);
    longOut = jsonString(json['long_out']);
    devInfo = jsonString(json['device_info2']);
    acc1 = jsonString(json['acc_1']);
    acc2 = jsonString(json['acc_2']);
    acc3 = jsonString(json['acc_3']);
    acc4 = jsonString(json['acc_4']);
    keterangan = jsonString(json['keterangan']);
    alasan = jsonString(json['alasan']);
    namaShift = jsonString(json['nama_shift']);
    isRead = jsonString(json['is_read']);
    entryAt = jsonString(json['entry_at']);
  }
}
