import 'package:absensi/app/data/helper/json_helper.dart';

class ServerApi {
  String? id;
  String? serverName;
  String? baseUrl;
  String? path;
  String? status;

  ServerApi({this.id, this.serverName, this.baseUrl, this.path, this.status});

  ServerApi.fromJson(Map<String, dynamic> json) {
    id = jsonNullableString(json['id']);
    serverName = jsonNullableString(json['server_name']);
    baseUrl = jsonNullableString(json['base_url']);
    path = jsonNullableString(json['path']);
    status = jsonNullableString(json['status']);
  }

 Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['server_name'] = serverName;
    data['base_url'] = baseUrl;
    data['path'] = path;
    data['status'] = status;
    return data;
  }
}
