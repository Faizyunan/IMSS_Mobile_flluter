import 'dart:convert';

GetUserResponseModel getUserResponseModelFromJson(String str) =>
    GetUserResponseModel.fromJson(json.decode(str));

String getUserResponseModelToJson(GetUserResponseModel data) =>
    json.encode(data.toJson());

class GetUserResponseModel {
  GetUserResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  bool success;
  String message;
  String data; // Ubah data menjadi String, karena data sekarang berisi nomor telepon

  factory GetUserResponseModel.fromJson(Map<String, dynamic> json) =>
      GetUserResponseModel(
        success: json["success"] ?? false, // Default to false if success is missing
        message: json["message"] ?? '',
        data: json["data"] ?? '', // Ambil data sebagai string
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data, // Data sekarang adalah nomor telepon dalam bentuk string
  };
}

class UserData {
  final int id;
  final String name;
  final String email;
  final String divisi;
  final String departemen;
  final String nip;
  final String jabatan;
  final String penempatan;
  final String noTelp;

  UserData({
    required this.id,
    this.name = '',
    this.email = '',
    this.divisi = '',
    this.departemen = '',
    this.nip = '',
    this.jabatan = '',
    this.penempatan = '',
    this.noTelp = '',
  });

  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
    id: json["id"] ?? 0, // Provide default 0 if id is missing
    name: json["name"] ?? '', // Default empty string if name is missing
    email: json["email"] ?? '',
    divisi: json["divisi"] ?? '',
    departemen: json["departemen"] ?? '',
    nip: json["nip"] ?? '',
    jabatan: json["jabatan"] ?? '',
    penempatan: json["penempatan"] ?? '',
    noTelp: json["no_telp"] ?? '', // Default empty string if noTelp is missing
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "divisi": divisi,
    "departemen": departemen,
    "nip": nip,
    "jabatan": jabatan,
    "penempatan": penempatan,
    "no_telp": noTelp, // Ensure correct key name
  };
}
