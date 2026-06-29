import 'dart:convert';

// Fungsi untuk melakukan parsing dari JSON string ke objek SavePresensiResponseModel
SavePresensiResponseModel savePresensiResponseModelFromJson(String str) =>
    SavePresensiResponseModel.fromJson(json.decode(str));

// Fungsi untuk mengubah objek SavePresensiResponseModel ke JSON string
String savePresensiResponseModelToJson(SavePresensiResponseModel data) =>
    json.encode(data.toJson());

class SavePresensiResponseModel {
  SavePresensiResponseModel({
    required this.success,
    required this.data,
    required this.message,
  });

  bool success;
  Data data;
  String message;

  // Factory method untuk membuat instance dari JSON
  factory SavePresensiResponseModel.fromJson(Map<String, dynamic> json) =>
      SavePresensiResponseModel(
        success: json["success"],
        data: Data.fromJson(json["data"]),
        message: json["message"],
      );

  // Method untuk mengubah instance ke dalam bentuk JSON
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
    required this.latitude,
    required this.longitude,
    required this.foto,
    required this.tanggal,
    this.masuk,
    this.pulang,
    required this.jamKerja,
    required this.createdAt,
    required this.updatedAt,
  });

  int id;
  int userId;
  String latitude;
  String longitude;
  String foto;
  DateTime tanggal;
  dynamic masuk;
  dynamic pulang;
  String jamKerja;
  DateTime createdAt;
  DateTime updatedAt;

  // Factory method untuk membuat instance dari JSON
  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["id"],
    userId: json["user_id"],
    latitude: json["latitude"],
    longitude: json["longitude"],
    foto: json["foto"],
    tanggal: DateTime.parse(json["tanggal"]),
    masuk: json["masuk"],
    pulang: json["pulang"],
    jamKerja: json["jam_kerja"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );

  // Method untuk mengubah instance ke dalam bentuk JSON
  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "latitude": latitude,
    "longitude": longitude,
    "foto": foto,
    "tanggal":
    "${tanggal.year.toString().padLeft(4, '0')}-${tanggal.month.toString().padLeft(2, '0')}-${tanggal.day.toString().padLeft(2, '0')}",
    "masuk": masuk,
    "pulang": pulang,
    "jam_kerja": jamKerja,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}
