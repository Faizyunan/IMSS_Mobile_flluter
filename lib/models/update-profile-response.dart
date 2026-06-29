import 'dart:convert';

UpdateProfileResponseModel updateProfileResponseModelFromJson(String str) =>
    UpdateProfileResponseModel.fromJson(json.decode(str));

class UpdateProfileResponseModel {
  final bool success;
  final String message;
  final UserData? data;

  UpdateProfileResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory UpdateProfileResponseModel.fromJson(Map<String, dynamic> json) {
    return UpdateProfileResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? 'Unknown error',
      data: json['data'] != null ? UserData.fromJson(json['data']) : null,
    );
  }
}

class UserData {
  final int id;
  final String name;
  final String email;
  final String divisi;
  final String nip;
  final String jabatan;
  final String status;
  final String noTelp;
  final String fotoProfil;
  final String? emailVerifiedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserData({
    required this.id,
    required this.name,
    required this.email,
    required this.divisi,
    required this.nip,
    required this.jabatan,
    required this.status,
    required this.noTelp,
    required this.fotoProfil,
    this.emailVerifiedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(String? date) {
      if (date == null || date.isEmpty) return null;
      try {
        return DateTime.parse(date);
      } catch (e) {
        // Log the parsing error if necessary
        return null;
      }
    }

    return UserData(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      divisi: json['divisi'] ?? '',
      nip: json['nip'] ?? '',
      jabatan: json['jabatan'] ?? '',
      status: json['status'] ?? '',
      noTelp: json['no_telp'] ?? '',
      fotoProfil: json['foto_profil'] ?? '',
      emailVerifiedAt: json['emailVerifiedAt'],
      createdAt: parseDate(json["created_at"]),
      updatedAt: parseDate(json["updated_at"]),
    );
  }
}
