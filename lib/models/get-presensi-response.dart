import 'dart:convert';

GetPresensiResponseModel getPresensiResponseModelFromJson(String str) =>
    GetPresensiResponseModel.fromJson(json.decode(str));

String getPresensiResponseModelToJson(GetPresensiResponseModel data) =>
    json.encode(data.toJson());

class GetPresensiResponseModel {
  GetPresensiResponseModel({
    required this.success,
    required this.data,
    required this.message,
  });

  bool success;
  List<Data> data;
  String message;

  factory GetPresensiResponseModel.fromJson(Map<String, dynamic> json) =>
      GetPresensiResponseModel(
        success: json["success"] ?? false,
        data: List<Data>.from(json["data"]?.map((x) => Data.fromJson(x)) ?? []),
        message: json["message"] ?? '',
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
    required this.latitude,
    required this.longitude,
    required this.tanggal,
    required this.masuk,
    required this.pulang,
    required this.createdAt,
    required this.updatedAt,
    required this.isHariIni,
  });

  int id;
  int userId;
  String latitude;
  String longitude;
  String tanggal;
  dynamic masuk;
  dynamic pulang;
  DateTime createdAt;
  DateTime updatedAt;
  bool isHariIni;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["id"] ?? 0,
    userId: json["user_id"] ?? 0,
    latitude: json["latitude"] ?? '',
    longitude: json["longitude"] ?? '',
    tanggal: json["tanggal"] ?? '',
    masuk: json["masuk"] ?? '',
    pulang: json["pulang"] ?? '',
    createdAt: DateTime.tryParse(json["created_at"] ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(json["updated_at"] ?? '') ?? DateTime.now(),
    isHariIni: json["is_hari_ini"] ?? false,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "latitude": latitude,
    "longitude": longitude,
    "tanggal": tanggal,
    "masuk": masuk,
    "pulang": pulang,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "is_hari_ini": isHariIni,
  };
}
