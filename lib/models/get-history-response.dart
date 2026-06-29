import 'dart:convert';
import 'dart:ffi';

GetHistoryResponseModel getHistoryResponseModelFromJson(String str) =>
    GetHistoryResponseModel.fromJson(json.decode(str));

String getHistoryResponseModelToJson(GetHistoryResponseModel data) =>
    json.encode(data.toJson());

class GetHistoryResponseModel {
  GetHistoryResponseModel({
    required this.success,
    required this.data,
    required this.message,
  });

  bool success;
  List<Data> data;
  String message;

  factory GetHistoryResponseModel.fromJson(Map<String, dynamic> json) =>
      GetHistoryResponseModel(
        success: json["success"],
        data: List<Data>.from(json["data"].map((x) => Data.fromJson(x))),
        message: json["message"],
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
    "message": message,
  };
}

class Data {
  Data({
    required this.id,
    required this.userId,
    required this.tanggal,
    required this.jenis,
    required this.tglAwal,
    required this.tglAkhir,
    required this.tglExtend,
    required this.keperluanCuti,
    required this.alamatCuti,
    required this.tujuanDinas,
    required this.keperluanDinas,
    required this.keperluanIzin,
    required this.jamKeluar,
    required this.jamKembali,
    required this.durasiDinas,
    required this.durasiCuti,
    required this.durasiExtend,
    required this.status,
    required this.statusExtend,
    required this.keterangan,
    required this.keterangan_extend,
    required this.keterangan_tolak_extend,
    required this.userName,
    required this.userDivisi,
    required this.userJabatan,
    required this.userNip,
    required this.userNoTelp,
    required this.createdAt,
    required this.updatedAt,
    required this.personilDinas,
  });

  int id;
  int userId;
  String tanggal;
  String jenis;
  String tglAwal;
  String tglAkhir;
  String tglExtend;
  dynamic keperluanCuti;
  dynamic alamatCuti;
  dynamic tujuanDinas;
  dynamic keperluanDinas;
  String keperluanIzin;
  String jamKeluar;
  String jamKembali;
  dynamic durasiDinas;
  dynamic durasiCuti;
  dynamic durasiExtend;
  String status;
  String statusExtend;
  dynamic keterangan;
  dynamic keterangan_extend;
  dynamic keterangan_tolak_extend;
  String userName;
  String userDivisi;
  String userNip;
  String userJabatan;
  String userNoTelp;
  DateTime createdAt;
  DateTime updatedAt;
  String personilDinas;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
      id: json["id"],
      userId: json["user_id"] ?? '',
      tanggal: json["tanggal"] ?? '',
      jenis: json["jenis"] ?? '',
      tglAwal: json["tgl_awal"] ?? '',
      tglAkhir: json["tgl_akhir"] ?? '',
      tglExtend: json["tgl_extend"] ?? '',
      keperluanCuti: json["keperluan_cuti"] ?? '',
      alamatCuti: json["alamat_cuti"] ?? '',
      tujuanDinas: json["tujuan_dinas"] ?? '',
      keperluanDinas: json["keperluan_dinas"] ?? '',
      keperluanIzin: json["keperluan_izin"] ?? '',
      jamKeluar: json["jam_keluar"] ?? '',
      jamKembali: json["jam_kembali"] ?? '',
      durasiDinas: json["durasi_dinas"] ?? '',
      durasiCuti: json["durasi_cuti"] ?? '',
      durasiExtend: json["durasi_extend"] ?? '',
      status: json["status"] ?? '',
      statusExtend: json["status_extend"] ?? '',
      keterangan: json["keterangan"] ?? '',
      keterangan_extend: json["keterangan_extend"] ?? '',
      keterangan_tolak_extend: json["keterangan_tolak_extend"] ?? '',
      userName: json["user_name"] ?? '',
      userDivisi: json["user_divisi"] ?? '',
      userJabatan: json["user_jabatan"] ?? '',
      userNip: json["user_nip"] ?? '',
      userNoTelp: json["user_no_telp"] ?? '',
      personilDinas: json["user_personil_dinas"] ?? '-',
      createdAt: DateTime.parse(json["created_at"]),
      updatedAt: DateTime.parse(json["updated_at"]));

  Map<String, dynamic> toJson() => {
    "id": id.toString(),
    "user_id": userId,
    "tanggal": tanggal,
    "jenis": jenis,
    "tgl_awal": tglAwal,
    "tgl_akhir": tglAkhir,
    "tgl_extend": tglExtend,
    "keperluan_cuti": keperluanCuti,
    "alamat_cuti": alamatCuti,
    "tujuan_dinas": tujuanDinas,
    "keperluan_dinas": keperluanDinas,
    "keperluan_izin": keperluanIzin,
    "jam_keluar": jamKeluar,
    "jam_kembali": jamKembali,
    "durasi_dinas": durasiDinas,
    "durasi_cuti": durasiCuti,
    "user_personil_dinas": personilDinas,
    "durasi_extend": durasiExtend,
    "status": status,
    "status_extend": statusExtend,
    "keterangan": keterangan,
    "keterangan_extend": keterangan_extend,
    "keterangan_tolak_extend": keterangan_tolak_extend,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}