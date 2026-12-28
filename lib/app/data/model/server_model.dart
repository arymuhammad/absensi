import 'package:absensi/app/data/helper/json_helper.dart';

class Srv {
  String? id;
  String? server;

  Srv({this.id, server});

  Srv.fromJson(Map<String, dynamic> json) {
    id = jsonNullableString(json['id']);
    server = jsonNullableString(json['server']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['server'] = server;
    return data;
  }
}