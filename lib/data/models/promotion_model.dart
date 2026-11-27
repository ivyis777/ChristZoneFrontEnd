
class PromotionModel {
  final int id;
  final String title;
  final String description;
  final String? url;
  final String? imageUrl;
  final String? expirationDate;
  final bool status;
  final String? createdAt;

  const PromotionModel({
    required this.id,
    required this.title,
    required this.description,
    this.url,
    this.imageUrl,
    this.expirationDate,
    required this.status,
    this.createdAt,
  });

  factory PromotionModel.fromJson(Map<String, dynamic> json) {
    return PromotionModel(
      id: _toInt(json['id']),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      url: _toNullableString(json['url']),
      imageUrl: _toNullableString(json['image']),
      expirationDate: _toNullableString(json['expiration_date']),
      status: _toBool(json['status']),
      createdAt: _toNullableString(json['created_at']),
    );
  }

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String? _toNullableString(dynamic value) {
    if (value == null) return null;

    final result = value.toString().trim();
    return result.isEmpty ? null : result;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;

    final normalized = value?.toString().toLowerCase().trim();
    return normalized == 'true' || normalized == '1';
  }
}
