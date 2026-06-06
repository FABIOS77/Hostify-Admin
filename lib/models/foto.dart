class Foto {
  int? id;
  String? url;
  int? lugarId;
  DateTime? createdAt;
  DateTime? updatedAt;

  Foto({
    this.id,
    this.url,
    this.lugarId,
    this.createdAt,this.updatedAt,
  });


  factory Foto.fromJson(Map<String, dynamic> json) {
    return Foto(
      id: json['id'],
      url: json['url'],
      lugarId: json['lugar_id'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }
}