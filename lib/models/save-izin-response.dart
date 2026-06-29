import 'dart:convert';

SaveIzinResponseModel saveIzinResponseModelFromJson(String str) =>
    SaveIzinResponseModel.fromJson(json.decode(str));

String saveIzinResponseModelToJson(SaveIzinResponseModel data) =>
    json.encode(data.toJson());

class SaveIzinResponseModel {
  SaveIzinResponseModel({
    required this.success,
    required this.data,
    required this.message,
  });

  bool success;
  Data data;
  String message;

  factory SaveIzinResponseModel.fromJson(Map<String, dynamic> json) =>
      SaveIzinResponseModel(
        success: json["success"],
        data: Data.fromJson(json["data"]),
        message: json["message"],
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data.toJson(),
    "message": message,
  };
}

class Data {
  Data({
    required this.id,
    required this.userId,
    required this.tanggal,
    required this.jenis,
    required this.keperluanIzin,
    required this.jamKeluar,
    required this.jamKembali,
    required this.createdAt,
    required this.updatedAt,
  });

  int id;
  int userId;
  DateTime tanggal;
  String jenis;
  String keperluanIzin;
  String jamKeluar;
  String jamKembali;
  DateTime createdAt;
  DateTime updatedAt;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
      id: json["id"],
      userId: json["user_id"],
      jenis: json["jenis"],
      tanggal: DateTime.parse(json["tanggal"]),
      keperluanIzin: json["keperluan_izin"],
      jamKeluar: json["jam_keluar"],
      jamKembali: json["jam_kembali"],
      createdAt: DateTime.parse(json["created_at"]),
      updatedAt: DateTime.parse(json["updated_at"]));

  Map<String, dynamic> toJson() => {
    "id": id.toString(),
    "user_id": userId,
    "jenis": jenis,
    "tanggal":
    "${tanggal.year.toString().padLeft(4, '0')}-${tanggal.month.toString().padLeft(2, '0')}-${tanggal.day.toString().padLeft(2, '0')}",
    "keperluan_izin": keperluanIzin,
    "jam_keluar": jamKeluar,
    "jam_kembali": jamKembali,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}