import 'package:absensi/app/data/helper/json_helper.dart';

class ReqLeaveModel {
  late String? uid;
  late String? idUser;
  late String? nama;
  late String? cabang;
  late String? namaCabang;
  late String? levelId;
  late String? namaLevel;
  late String? parentId;
  late String? jenisCuti;
  late String? tgl1;
  late String? tgl2;
  late String? jumlahCuti;
  late String? alasan;
  late String? alamat;
  late String? telp;
  late String? idUserPengganti;
  late String? userPengganti;
  late String? levelUserPengganti;
  late String? acc1;
  late String? namaAcc1;
  late String? acc2;
  late String? namaAcc2;
  late String? acc3;
  late String? namaAcc3;
  late String? acc4;
  late String? namaAcc4;
  late String? status;
  late String? tglBuat;
  late String? sign;
  late String? attachFile;

  ReqLeaveModel({
    this.uid,
    this.idUser,
    this.nama,
    this.cabang,
    this.namaCabang,
    this.levelId,
    this.namaLevel,
    this.parentId,
    this.jenisCuti,
    this.tgl1,
    this.tgl2,
    this.jumlahCuti,
    this.alasan,
    this.alamat,
    this.telp,
    this.idUserPengganti,
    this.userPengganti,
    this.levelUserPengganti,
    this.acc1,
    this.namaAcc1,
    this.acc2,
    this.namaAcc2,
    this.acc3,
    this.namaAcc3,
    this.acc4,
    this.namaAcc4,
    this.status,
    this.tglBuat,
    this.sign,
    this.attachFile,
  });

  ReqLeaveModel.fromJson(Map<String, dynamic> json) {
    uid = jsonNullableString(json['uid']);
    idUser = jsonNullableString(json['id_user']);
    nama = jsonNullableString(json['nama']);
    cabang = jsonNullableString(json['kode_cabang']);
    namaCabang = jsonNullableString(json['nama_cabang']);
    levelId = jsonString(json['level'] ?? '');
    namaLevel = jsonString(json['levelMain'] ?? '');
    parentId = jsonString(json['parent_id'] ?? '');
    jenisCuti = jsonNullableString(json['jenis_cuti']);
    tgl1 = jsonNullableString(json['tanggal_mulai']);
    tgl2 = jsonNullableString(json['tanggal_selesai']);
    jumlahCuti = jsonNullableString(json['jumlah_cuti']);
    alasan = jsonNullableString(json['alasan_cuti']);
    alamat = jsonNullableString(json['alamat']);
    telp = jsonNullableString(json['telp']);
    idUserPengganti = jsonNullableString(json['id_user_pengganti']);
    userPengganti = jsonString(json['user_pengganti'] ?? '');
    levelUserPengganti = jsonString(json['levelPengganti'] ?? '');
    acc1 = jsonNullableString(json['acc_1']);
    namaAcc1 = jsonNullableString(json['nama_acc_1']);
    acc2 = jsonNullableString(json['acc_2']);
    namaAcc2 = jsonNullableString(json['nama_acc_2']);
    acc3 = jsonNullableString(json['acc_3']);
    namaAcc3 = jsonNullableString(json['nama_acc_3']);
    acc4 = jsonNullableString(json['acc_4']);
    namaAcc4 = jsonNullableString(json['nama_acc_4']);
    status = jsonNullableString(json['status']);
    tglBuat = jsonNullableString(json['tgl_buat']);
    sign = jsonNullableString(json['sign']);
    attachFile = jsonNullableString(json['attach_file']);
  }
}
