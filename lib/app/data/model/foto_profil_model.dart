import 'package:absensi/app/data/helper/json_helper.dart';

class FotoProfil {
  late String? foto;

  FotoProfil({this.foto});
  FotoProfil.fromJson(Map<String, dynamic> json) {
    foto = jsonNullableString(json['foto']);
  }
}
