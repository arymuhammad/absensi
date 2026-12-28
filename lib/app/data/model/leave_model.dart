import 'package:absensi/app/data/helper/json_helper.dart';

class LeaveModel {
  String? id;
  String? name;
  String? duration;

  LeaveModel({this.id, this.name, this.duration});

  LeaveModel.fromJson(Map<String, dynamic> json) {
    final parsedId = jsonNullableString(json['id']);
    final parsedName = jsonNullableString(json['name']);
    final parsedDuration = jsonNullableString(json['duration']);

    id = parsedId;
    name = parsedName;
    duration = parsedDuration;
  }
}
