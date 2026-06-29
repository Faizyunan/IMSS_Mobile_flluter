class GetPersonilResponseModel {
  bool success;
  String message;
  List<PersonilData> data;

  GetPersonilResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory GetPersonilResponseModel.fromJson(Map<String, dynamic> json) {
    return GetPersonilResponseModel(
      success: json['success'],
      message: json['message'],
      data: List<PersonilData>.from(
        json['data'].map((x) => PersonilData.fromJson(x)),
      ),
    );
  }
}

class PersonilData {
  String? id;
  String? nip;
  String? name;
  String? divisi;

  PersonilData({this.id, this.nip, this.name, this.divisi});

  factory PersonilData.fromJson(Map<String, dynamic> json) {
    return PersonilData(
      id: json['id'],
      nip: json['nip'],
      name: json['name'],
      divisi: json['divisi'],
    );
  }
}
