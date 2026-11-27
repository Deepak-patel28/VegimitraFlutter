class CategoryModel {
  final int id;
  final String name;
  final String code;
  final String? description;
  final String? imageUrl;
  final int sortOrder;

  CategoryModel({
    required this.id,
    required this.name,
    required this.code,
    this.description,
    this.imageUrl,
    required this.sortOrder,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      description: json['description'],
      imageUrl: json['imageUrl'],
      sortOrder: json['sortOrder'] ?? 0,
    );
  }
}
