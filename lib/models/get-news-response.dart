import 'dart:convert';

GetNewsResponseModel newsResponseModelFromJson(String str) =>
    GetNewsResponseModel.fromJson(json.decode(str));

String newsResponseModelToJson(GetNewsResponseModel data) =>
    json.encode(data.toJson());

class GetNewsResponseModel {
  GetNewsResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  bool success;
  String message;
  List<NewsData> data;

  factory GetNewsResponseModel.fromJson(Map<String, dynamic> json) {
    return GetNewsResponseModel(
      success: json["success"] ?? false,
      message: json["message"] ?? 'No message provided',
      data: json["data"] != null
          ? List<NewsData>.from(json["data"].map((x) => NewsData.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data.map((x) => x.toJson()).toList(),
  };
}

class NewsData {
  final int id;
  final String title;
  final String content;
  final String imageUrl;
  final String createdAt;

  NewsData({
    required this.id,
    required this.title,
    required this.content,
    required this.imageUrl,
    required this.createdAt,
  });

  factory NewsData.fromJson(Map<String, dynamic> json) {
    // Handle null or missing fields gracefully except for id
    if (!json.containsKey("id") || json["id"] == null) {
      throw FormatException('Missing or null id');
    }

    return NewsData(
      id: json["id"],
      title: json["title"] ?? 'No title',
      content: json["content"] ?? 'No content',
      imageUrl: json["image_url"] ?? '',
      createdAt: json["created_at"] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "content": content,
    "image_url": imageUrl,
    "created_at": createdAt,
  };
}
