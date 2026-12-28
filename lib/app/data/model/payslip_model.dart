import 'package:absensi/app/data/helper/json_helper.dart';

class PayslipModel {
  late String? periode;
  late String? empId;
  late String? empName;
  late String? empStat;
  late String? position;
  late String? joinDate;
  late String? totalWorkDay;
  late String? basicSalary;
  late String? refund;
  late String? allowance;
  late String? bpjs;
  late String? totalLate;
  late String? lateCut;
  late String? totalAbsent;
  late String? absentCut;
  late String? totalSick;
  late String? sickCut;
  late String? totalClearance;
  late String? clearanceCut;
  late String? customCutName;
  late String? totalCustomCut;
  late String? totalReceipts;
  late String? totalCut;
  late String? totalReceivedByEmp;
  late String? createdAt;

  PayslipModel({
    this.periode,
    this.empId,
    this.empName,
    this.empStat,
    this.position,
    this.joinDate,
    this.totalWorkDay,
    this.basicSalary,
    this.refund,
    this.allowance,
    this.bpjs,
    this.totalLate,
    this.lateCut,
    this.totalAbsent,
    this.absentCut,
    this.totalSick,
    this.sickCut,
    this.totalClearance,
    this.clearanceCut,
    this.customCutName,
    this.totalCustomCut,
    this.totalReceipts,
    this.totalCut,
    this.totalReceivedByEmp,
    this.createdAt,
  });

  PayslipModel.fromJson(Map<String, dynamic> json) {
    periode = jsonNullableString(json['periode']);
    empId = jsonNullableString(json['emp_id']);
    empName = jsonNullableString(json['emp_name']);
    empStat = jsonNullableString(json['emp_stat']);
    position = jsonNullableString(json['position']);
    joinDate = jsonNullableString(json['join_date']);
    totalWorkDay = jsonNullableString(json['total_work_days']);
    basicSalary = jsonNullableString(json['basic_salary']);
    refund = jsonNullableString(json['refund']);
    allowance = jsonNullableString(json['allowance']);
    bpjs = jsonNullableString(json['bpjs']);
    totalLate = jsonNullableString(json['total_late']);
    lateCut = jsonNullableString(json['late_cut']);
    totalAbsent = jsonNullableString(json['total_absent']);
    absentCut = jsonNullableString(json['absent_cut']);
    totalSick = jsonNullableString(json['total_sick']);
    sickCut = jsonNullableString(json['sick_cut']);
    totalClearance = jsonNullableString(json['total_clearance']);
    clearanceCut = jsonNullableString(json['clearance_cut']);
    customCutName = jsonNullableString(json['cst_cut_name']);
    totalCustomCut = jsonNullableString(json['total_cst_cut']);
    totalReceipts = jsonNullableString(json['total_receipts']);
    totalCut = jsonNullableString(json['total_cut']);
    totalReceivedByEmp = jsonNullableString(json['total_received_by_emp']);
    createdAt = jsonNullableString(json['created_at']);
  }
}
