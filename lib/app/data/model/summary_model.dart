import 'package:absensi/app/data/helper/json_helper.dart';

class SummaryModel {
  final String month;
  final String visit;
  final int totalActivity;
  final List<SummaryLocation> locations;
  final int totalCutiHari;
  final int totalIzin;

  SummaryModel({
    required this.month,
    required this.visit,
    required this.totalActivity,
    required this.locations,
    required this.totalCutiHari,
    required this.totalIzin,
  });

  factory SummaryModel.fromJson(Map<String, dynamic> json) {
    return SummaryModel(
      month: jsonString(json['month'], ''),
      visit: jsonString(json['visit'], '0'),
      totalActivity: jsonInt(json['total_activity']),
      locations:
          (json['locations'] as List<dynamic>? ?? [])
              .map(
                (item) =>
                    SummaryLocation.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList(),
      totalCutiHari: jsonInt(json['total_cuti_hari']),
      totalIzin: jsonInt(json['total_izin']),
    );
  }

  factory SummaryModel.empty({String month = '', String visit = '0'}) {
    return SummaryModel(
      month: month,
      visit: visit,
      totalActivity: 0,
      locations: [],
      totalCutiHari: 0,
      totalIzin: 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'month': month,
      'visit': visit,
      'total_activity': totalActivity,
      'locations': locations.map((e) => e.toJson()).toList(),
      'total_cuti_hari': totalCutiHari,
      'total_izin': totalIzin,
    };
  }
}

class SummaryLocation {
  final String kodeCabang;
  final String namaCabang;
  final int total;
  final List<SummaryMarker> markers;

  SummaryLocation({
    required this.kodeCabang,
    required this.namaCabang,
    required this.total,
    required this.markers,
  });

  factory SummaryLocation.fromJson(Map<String, dynamic> json) {
    return SummaryLocation(
      kodeCabang: jsonString(json['kode_cabang'], ''),
      namaCabang: jsonString(json['nama_cabang'], ''),
      total: jsonInt(json['total']),
      markers:
          (json['markers'] as List<dynamic>? ?? [])
              .map(
                (item) =>
                    SummaryMarker.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kode_cabang': kodeCabang,
      'nama_cabang': namaCabang,
      'total': total,
      'markers': markers.map((e) => e.toJson()).toList(),
    };
  }
}

class SummaryMarker {
  final double latitude;
  final double longitude;
  final int count;

  SummaryMarker({
    required this.latitude,
    required this.longitude,
    required this.count,
  });

  factory SummaryMarker.fromJson(Map<String, dynamic> json) {
    return SummaryMarker(
      latitude: jsonDouble(json['latitude']),
      longitude: jsonDouble(json['longitude']),
      count: jsonInt(json['count']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'latitude': latitude, 'longitude': longitude, 'count': count};
  }
}
