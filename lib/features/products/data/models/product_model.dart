class ProductModel {
  final int id;
  final int categoryId;
  final String categoryName;
  final int unitId;
  final String unitName;
  final String name;
  final String code;
  final String? description;
  final double sellingPrice;
  final String? imageUrl;
  final int sortOrder;

  ProductModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.unitId,
    required this.unitName,
    required this.name,
    required this.code,
    this.description,
    required this.sellingPrice,
    this.imageUrl,
    required this.sortOrder,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      categoryId: json['categoryId'],
      categoryName: json['categoryName'] ?? '',
      unitId: json['unitId'],
      unitName: json['unitName'] ?? '',
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      description: json['description'],
      sellingPrice: (json['sellingPrice'] as num).toDouble(),
      imageUrl: json['imageUrl'],
      sortOrder: json['sortOrder'] ?? 0,
    );
  }
}
