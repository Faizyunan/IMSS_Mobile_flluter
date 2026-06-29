import 'dart:convert';

// Fungsi untuk mengubah string JSON menjadi objek SaveDinasResponseModel
SaveDinasResponseModel saveDinasResponseModelFromJson(String str) =>
    SaveDinasResponseModel.fromJson(json.decode(str));

// Fungsi untuk mengubah objek SaveDinasResponseModel menjadi string JSON
String saveDinasResponseModelToJson(SaveDinasResponseModel data) =>
    json.encode(data.toJson());

// Kelas untuk menampung respon dari API
class SaveDinasResponseModel {
  SaveDinasResponseModel({
    required this.success,
    required this.data,
    required this.message,
  });

  bool success;
  Data data;
  String message;

  factory SaveDinasResponseModel.fromJson(Map<String, dynamic> json) =>
      SaveDinasResponseModel(
        success: json["success"],
        data: Data.fromJson(json["data"]),
        message: json["message"] ?? '', // Handle null values
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": data.toJson(),
    "message": message,
  };
}

// Kelas Data untuk menampung data detail pengajuan dinas
class Data {
  Data({
    required this.id,
    required this.userId,
    required this.tujuanDinas,
    required this.tanggal,
    required this.keperluanDinas,
    required this.durasiDinas,
    required this.tglAwal,
    required this.tglAkhir,
    required this.createdAt,
    required this.updatedAt,
  });

  int id;
  int userId;
  String tujuanDinas;
  String keperluanDinas;
  dynamic durasiDinas;
  String tglAwal;
  String tglAkhir;
  DateTime tanggal;
  DateTime createdAt;
  DateTime updatedAt;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["id"],
    userId: json["user_id"],
    tujuanDinas: json["tujuan_dinas"],
    keperluanDinas: json["keperluan_dinas"],
    durasiDinas: json["durasi_dinas"],
    tglAwal: json["tgl_awal"],
    tglAkhir: json["tgl_akhir"],
    tanggal: DateTime.parse(json["tanggal"]),
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id.toString(),
    "user_id": userId,
    "tujuan_dinas": tujuanDinas,
    "keperluan_dinas": keperluanDinas,
    "durasi_dinas": durasiDinas,
    "tgl_awal": tglAwal,
    "tgl_akhir": tglAkhir,
    "tanggal": tanggal.toIso8601String(),
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}
