import 'package:absensi/app/data/helper/json_helper.dart';

class OvertimeModel {
  String? id;
  String? idUser;
  String? branchCode;
  String? branchName;
  String? name;
  String? level;
  String? photo;
  String? initDate;
  String? endDate;
  String? start;
  String? end;
  String? remark;
  String? status;
  String? acc1;
  String? acc2;
  String? acc3;
  String? acc4;
  String? createdAt;

  OvertimeModel({
    this.id,
    this.idUser,
    this.branchCode,
    this.branchName,
    this.name,
    this.level,
    this.photo,
    this.initDate,
    this.endDate,
    this.start,
    this.end,
    this.remark,
    this.status,
    this.acc1,
    this.acc2,
    this.acc3,
    this.acc4,
    this.createdAt,
  });

  OvertimeModel.fromJson(Map<String, dynamic> json) {
    id = jsonNullableString(json['id']);
    idUser = jsonNullableString(json['id_user']);
    branchCode = jsonNullableString(json['branch_code']);
    branchName = jsonNullableString(json['nama_cabang']);
    name = jsonNullableString(json['name']);
    level = jsonNullableString(json['level']);
    photo = jsonNullableString(json['photo']);
    initDate = jsonNullableString(json['init_date']);
    endDate = jsonNullableString(json['end_date']);
    start = jsonNullableString(json['start']);
    end = jsonNullableString(json['end']);
    remark = jsonNullableString(json['remark']);
    status = jsonNullableString(json['status']);
    acc1 = jsonNullableString(json['acc_1']);
    acc2 = jsonNullableString(json['acc_2']);
    acc3 = jsonNullableString(json['acc_3']);
    acc4 = jsonNullableString(json['acc_4']);
    createdAt = jsonNullableString(json['created_at']);
  }
}
