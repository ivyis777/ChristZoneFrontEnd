class CategoryModel {
  final int id;
  final String name;
  final String? imageUrl;
  final bool isActive;

  const CategoryModel({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.isActive,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: _toInt(json['store_category_id'] ?? json['id']),
      name: (json['name'] ?? '').toString(),
      imageUrl: _toNullableString(
        json['image_url'] ?? json['image'],
      ),
      isActive: _toBool(json['is_active']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;

    final text = value?.toString().toLowerCase();
    return text == 'true' || text == '1';
  }

  static String? _toNullableString(dynamic value) {
    if (value == null) return null;

    final result = value.toString().trim();
    return result.isEmpty ? null : result;
  }
}