import 'dart:convert';

GetCalendarPresensiResponseModel getCalendarPresensiResponseModelFromJson(String str) =>
    GetCalendarPresensiResponseModel.fromJson(json.decode(str));

String getCalendarPresensiResponseModelToJson(GetCalendarPresensiResponseModel data) =>
    json.encode(data.toJson());

class GetCalendarPresensiResponseModel {
  GetCalendarPresensiResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  bool success;
  String message;
  List<CalendarPresensiData> data;

  factory GetCalendarPresensiResponseModel.fromJson(Map<String, dynamic> json) =>
      GetCalendarPresensiResponseModel(
        success: json["success"],
        message: json["message"],
        data: List<CalendarPresensiData>.from(
          json["data"].map((x) => CalendarPresensiData.fromJson(x)),
        ),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class CalendarPresensiData {
  final int id;
  final String userName;
  final String tanggal;
  final String tipe;
  final String keterangan;
  final bool isSelf;

  CalendarPresensiData({
    required this.id,
    required this.userName,
    required this.tanggal,
    required this.tipe,
    required this.keterangan,
    required this.isSelf,
  });

  factory CalendarPresensiData.fromJson(Map<String, dynamic> json) =>
      CalendarPresensiData(
        id: json["id"] ?? 0,
        userName: json["user_name"] ?? '',
        tanggal: json["tanggal"] ?? '',
        tipe: json["tipe"] ?? '',
        keterangan: json["keterangan"] ?? '',
        isSelf: json["is_self"] ?? false, // Ambil dari JSON
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_name": userName,
    "tanggal": tanggal,
    "tipe": tipe,
    "keterangan": keterangan,
    "is_self": isSelf, // Sertakan saat encode ke JSON
  };
}