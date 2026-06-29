import 'dart:convert';

SaveCutiResponseModel saveCutiResponseModelFromJson(String str) =>
    SaveCutiResponseModel.fromJson(json.decode(str));

String saveCutiResponseModelToJson(SaveCutiResponseModel data) =>
    json.encode(data.toJson());

class SaveCutiResponseModel {
  SaveCutiResponseModel({
    required this.success,
    required this.data,
    required this.message,
  });

  bool success;
  Data data;
  String message;

  factory SaveCutiResponseModel.fromJson(Map<String, dynamic> json) =>
      SaveCutiResponseModel(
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
    required this.jenis,
    required this.tanggal,
    required this.tglAwal,
    required this.tglAkhir,
    required this.durasiCuti,
    required this.keperluanCuti,
    required this.alamatCuti,
    required this.createdAt,
    required this.updatedAt,
  });

  int id;
  int userId;
  DateTime tanggal;
  String jenis;
  String tglAwal;
  String tglAkhir;
  String durasiCuti;
  String keperluanCuti;
  String alamatCuti;
  DateTime createdAt;
  DateTime updatedAt;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
      id: json["id"],
      userId: json["user_id"],
      jenis: json["jenis"],
      tanggal: DateTime.parse(json["tanggal"]),
      tglAwal: json["tgl_awal"],
      tglAkhir: json["tgl_akhir"],
      durasiCuti: json["durasi_cuti"],
      keperluanCuti: json["keperluan_cuti"],
      alamatCuti: json["alamat_cuti"],
      createdAt: DateTime.parse(json["created_at"]),
      updatedAt: DateTime.parse(json["updated_at"]));

  Map<String, dynamic> toJson() => {
        "id": id.toString(),
        "user_id": userId,
        "jenis": jenis,
        "tanggal":
            "${tanggal.year.toString().padLeft(4, '0')}-${tanggal.month.toString().padLeft(2, '0')}-${tanggal.day.toString().padLeft(2, '0')}",
        "tgl_awal": tglAwal,
        "tgl_akhir": tglAkhir,
        "durasi_cuti": durasiCuti,
        "keperluan_cuti": keperluanCuti,
        "alamat_cuti": alamatCuti,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
      };
}
