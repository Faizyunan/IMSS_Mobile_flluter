import 'dart:convert';

MessageResponseModel messageResponseModelFromJson(String str) =>
    MessageResponseModel.fromJson(json.decode(str));

String messageResponseModelToJson(MessageResponseModel data) =>
    json.encode(data.toJson());

class MessageResponseModel {
  MessageResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  bool success;
  String message;
  List<MessageData> data;

  factory MessageResponseModel.fromJson(Map<String, dynamic> json) =>
      MessageResponseModel(
        success: json["success"],
        message: json["message"],
        data: List<MessageData>.from(
            json["data"].map((x) => MessageData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class MessageData {
  final int id;
  final String title;
  final String content;
  final DateTime timestamp;

  MessageData({
    required this.id,
    required this.title,
    required this.content,
    required this.timestamp,
  });

  factory MessageData.fromJson(Map<String, dynamic> json) => MessageData(
    id: json["id"],
    title: json["title"],
    content: json["content"],
    timestamp: DateTime.parse(json["timestamp"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "content": content,
    "timestamp": timestamp.toIso8601String(),
  };
}
