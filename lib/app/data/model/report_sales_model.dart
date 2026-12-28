import 'package:absensi/app/data/helper/json_helper.dart';

class ReportSales {
  String? cabang;
  String? brandCabang;
  String? alias;
  String? tanggal;
  String? sales;
  String? salesAmount;

  ReportSales(
      {this.cabang,
      this.brandCabang,
      this.alias,
      this.tanggal,
      this.sales,
      this.salesAmount});
  ReportSales.fromJson(Map<String, dynamic> json) {
    cabang = jsonNullableString(json['Cabang']);
    brandCabang = jsonNullableString(json['brand_cabang']);
    alias = jsonNullableString(json['Alias']);
    tanggal = jsonNullableString(json['Tanggal']);
    sales = jsonNullableString(json['SALES']);
    salesAmount = jsonNullableString(json['SALES_AMOUNT']);
  }
}
