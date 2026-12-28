import 'package:absensi/app/data/helper/json_helper.dart';

class PayslipStoreModel {
  late String? periode;
  late String? empId;
  late String? empName;
  late String? position;
  late String? joinDate;
  late String? tk;
  late String? basicSalary;
  late String? allowance;
  late String? payPerDay;
  late String? netSalary;
  late String? tk2;
  late String? presenceAllowance;
  late String? totalJab;
  late String? perDay;
  late String? rangeSubsidy;
  late String? boardingAllowance;
  late String? holidayOvertime;
  late String? overtime;
  late String? bonus;
  late String? refund;
  late String? totalIncome;
  late String? deposit;
  late String? late;
  late String? ais;
  late String? uniform;
  late String? so;
  late String? totalCut;
  late String? netSalary2;
  late String? netSalaryRoundTf;
  late String? rekBri;
  late String? createdAt;

  PayslipStoreModel({
    this.periode,
    this.empId,
    this.empName,
    this.position,
    this.joinDate,
    this.tk,
    this.basicSalary,
    this.allowance,
    this.payPerDay,
    this.netSalary,
    this.tk2,
    this.presenceAllowance,
    this.totalJab,
    this.perDay,
    this.rangeSubsidy,
    this.boardingAllowance,
    this.holidayOvertime,
    this.overtime,
    this.bonus,
    this.refund,
    this.totalIncome,
    this.deposit,
    this.late,
    this.ais,
    this.uniform,
    this.so,
    this.totalCut,
    this.netSalary2,
    this.netSalaryRoundTf,
    this.rekBri,
    this.createdAt,
  });

  PayslipStoreModel.fromJson(Map<String, dynamic> json) {
    periode = jsonNullableString(json['periode']);
    empId = jsonNullableString(json['emp_id']);
    empName = jsonNullableString(json['emp_name']);
    position = jsonNullableString(json['position']);
    joinDate = jsonNullableString(json['join_date']);
    tk = jsonNullableString(json['tk']);
    basicSalary = jsonNullableString(json['basic_salary']);
    allowance = jsonNullableString(json['allowance']);
    payPerDay = jsonNullableString(json['pay_per_day']);
    netSalary = jsonNullableString(json['net_salary']);
    tk2 = jsonNullableString(json['tk_2']);
    presenceAllowance = jsonNullableString(json['presence_allowance']);
    totalJab = jsonNullableString(json['total_jab']);
    perDay = jsonNullableString(json['per_day']);
    rangeSubsidy = jsonNullableString(json['range_subsidy']);
    boardingAllowance = jsonNullableString(json['boarding_allowance']);
    holidayOvertime = jsonNullableString(json['holiday_overtime']);
    overtime = jsonNullableString(json['overtime']);
    bonus = jsonNullableString(json['bonus']);
    refund = jsonNullableString(json['refund']);
    totalIncome = jsonNullableString(json['total_income']);
    deposit = jsonNullableString(json['deposit']);
    late = jsonNullableString(json['late']);
    ais = jsonNullableString(json['ais']);
    uniform = jsonNullableString(json['uniform']);
    so = jsonNullableString(json['so']);
    totalCut = jsonNullableString(json['total_cut']);
    netSalary2 = jsonNullableString(json['net_salary_2']);
    netSalaryRoundTf = jsonNullableString(json['net_salary_round_tf']);
    rekBri = jsonNullableString(json['rek_bri']);
    createdAt = jsonNullableString(json['created_at']);
  }
}
