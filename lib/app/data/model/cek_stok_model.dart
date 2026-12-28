import 'package:absensi/app/data/helper/json_helper.dart';

class CekStok {
  String? kodeBarang;
  String? namaBarang;
  String? departemen;
  String? kelompok;
  String? subKelompok;
  String? merk;
  String? warna;
  String? ukuran;
  String? sisa;

  CekStok(
      {this.kodeBarang,
      this.namaBarang,
      this.departemen,
      this.kelompok,
      this.subKelompok,
      this.merk,
      this.warna,
      this.ukuran,
      this.sisa});

  CekStok.fromJson(Map<String, dynamic> json) {
    kodeBarang = jsonNullableString(json['Kode_Barang']);
    namaBarang = jsonNullableString(json['nama_barang']);
    departemen = jsonNullableString(json['Departemen']);
    kelompok = jsonNullableString(json['Kelompok']);
    subKelompok = jsonNullableString(json['SubKelompok']);
    merk = jsonNullableString(json['Merk']);
    warna = jsonNullableString(json['Warna']);
    ukuran = jsonNullableString(json['Ukuran']);
    sisa = jsonNullableString(json['SISA']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Kode_Barang'] = kodeBarang;
    data['Nama_Barang'] = namaBarang;
    data['Departemen'] = departemen;
    data['Kelompok'] = kelompok;
    data['SubKelompok'] = subKelompok;
    data['Merk'] = merk;
    data['Warna'] = warna;
    data['Ukuran'] = ukuran;
    data['SISA'] = sisa;
    return data;
  }
}