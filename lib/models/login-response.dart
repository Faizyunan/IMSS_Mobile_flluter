import 'dart:convert';

LoginResponseModel loginResponseModelFromJson(String str) =>
    LoginResponseModel.fromJson(json.decode(str));

String loginResponseModelToJson(LoginResponseModel data) =>
    json.encode(data.toJson());

class LoginResponseModel {
  LoginResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  bool success;
  String message;
  UserData data;

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      LoginResponseModel(
        success: json["success"],
        message: json["message"],
        data: UserData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data.toJson(),
  };
}

class UserData {
  final int id;
  final String name;
  final String? email;
  final String divisi;
  final String departemen;
  final String bagian;
  final String nip;
  final String jabatan;
  final String penempatan;
  final String? status;
  final String? noTelp;
  final String? fotoProfil;
  final String? emailVerifiedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String token;
  final String fcmToken;
  final String tokenType;

  UserData({
    required this.id,
    required this.name,
    this.email,
    required this.divisi,
    required this.departemen,
    required this.bagian,
    required this.nip,
    required this.jabatan,
    required this.penempatan,
    this.status,
    this.noTelp,
    this.fotoProfil,
    this.emailVerifiedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.token,
    required this.fcmToken,
    required this.tokenType,
  });

  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
    id: json["id"],
    name: json["name"] ?? '',
    email: json["email"] ?? '',
    divisi: json["divisi"] ?? '',
    departemen: json["departemen"] ?? '',
    bagian: json["bagian"] ?? '',
    nip: json["nip"] ?? '',
    jabatan: json["jabatan"] ?? '',
    penempatan: json["penempatan"] ?? '',
    status: json["status"] ?? '',
    noTelp: json["no_telp"] ?? '',
    fotoProfil: json["foto_profil"] ?? '',
    emailVerifiedAt: json["email_verified_at"] ?? '',
    createdAt: json["created_at"] != null
        ? DateTime.parse(json["created_at"])
        : DateTime.now(),
    updatedAt: json["updated_at"] != null
        ? DateTime.parse(json["updated_at"])
        : DateTime.now(),
    token: json["token"] ?? '',
    fcmToken: json["fcm_token"] ?? '',
    tokenType: json["token_type"] ?? '',
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "divisi": divisi,
    "departemen": departemen,
    "bagian": bagian,
    "nip": nip,
    "jabatan": jabatan,
    "penempatan": penempatan,
    "status": status,
    "no_telp": noTelp,
    "foto_profil": fotoProfil,
    "email_verified_at": emailVerifiedAt,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "token": token,
    "fcm_token": fcmToken,
    "token_type": tokenType,
  };
}
