class UrlModel {
  final int id;
  final String originalUrl;
  final String shortCode;
  final int clicks;
  final DateTime? createdAt;
  final int userId;

  UrlModel({
    required this.id,
    required this.originalUrl,
    required this.shortCode,
    required this.clicks,
    this.createdAt,
    required this.userId,
  });

  factory UrlModel.fromJson(Map<String, dynamic> json) {
    return UrlModel(
      id: json['id'] as int,
      originalUrl: json['original_url'] as String,
      shortCode: json['short_code'] as String,
      clicks: json['clicks'] as int,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      userId: json['user_id'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'original_url': originalUrl,
      'short_code': shortCode,
      'clicks': clicks,
      'created_at': createdAt?.toIso8601String(),
      'user_id': userId,
    };
  }

  String get shortUrl => 'http://127.0.0.1:8000/l/$shortCode';
}
