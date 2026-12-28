import 'package:absensi/app/data/helper/json_helper.dart';

class PermissionModel {
  String? id;
  String? idUser;
  String? nama;
  String? level;
  String? namaCabang;
  String? tanggalMulai;
  String? tanggalSelesai;
  String? alasan;
  String? lampiran;

  String? acc1;
  String? acc2;
  String? acc3;
  String? acc4;

  String? noteAcc1;
  String? noteAcc2;
  String? noteAcc3;
  String? noteAcc4;

  String? createdAt;
  String? status;

  String? photo;

  PermissionModel({
    this.id,
    this.idUser,
    this.nama,
    this.level,
    this.namaCabang,
    this.tanggalMulai,
    this.tanggalSelesai,
    this.alasan,
    this.lampiran,
    this.acc1,
    this.acc2,
    this.acc3,
    this.acc4,
    this.noteAcc1,
    this.noteAcc2,
    this.noteAcc3,
    this.noteAcc4,
    this.createdAt,
    this.status,
    this.photo,
  });

  factory PermissionModel.fromJson(Map<String, dynamic> json) {
    return PermissionModel(
      id: jsonNullableString(json['id']),
      idUser: jsonNullableString(json['id_user']),
      nama: jsonNullableString(json['nama']),
      level: jsonNullableString(json['level']),
      namaCabang: jsonNullableString(json['nama_cabang']),
      tanggalMulai: jsonNullableString(json['tanggal_mulai']),
      tanggalSelesai: jsonNullableString(json['tanggal_selesai']),
      alasan: jsonNullableString(json['alasan']),
      lampiran: jsonNullableString(json['lampiran']),

      acc1: jsonNullableString(json['acc_1']),
      acc2: jsonNullableString(json['acc_2']),
      acc3: jsonNullableString(json['acc_3']),
      acc4: jsonNullableString(json['acc_4']),

      noteAcc1: jsonNullableString(json['note_acc_1']),
      noteAcc2: jsonNullableString(json['note_acc_2']),
      noteAcc3: jsonNullableString(json['note_acc_3']),
      noteAcc4: jsonNullableString(json['note_acc_4']),

      createdAt: jsonNullableString(json['created_at']),
      status: jsonNullableString(json['status']),
      photo: jsonNullableString(json['photo']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_user': idUser,
      'nama': nama,
      'level': level,
      'tanggal_mulai': tanggalMulai,
      'tanggal_selesai': tanggalSelesai,
      'alasan': alasan,
      'lampiran': lampiran,
      'acc_1': acc1,
      'acc_2': acc2,
      'acc_3': acc3,
      'acc_4': acc4,
      'note_acc_1': noteAcc1,
      'note_acc_2': noteAcc2,
      'note_acc_3': noteAcc3,
      'note_acc_4': noteAcc4,
      'created_at': createdAt,
      'status': status,
      'photo': photo,
    };
  }
}
