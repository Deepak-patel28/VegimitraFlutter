class UserTypeModel {
  final int id;
  final String name;
  final String code;
  final String description;
  final String icon;
  final int sortOrder;
  final double minOrderPrice;
  const UserTypeModel({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.icon,
    required this.sortOrder,
    required this.minOrderPrice,
  });

  factory UserTypeModel.fromJson(Map<String, dynamic> json) {
    return UserTypeModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? 'storefront',
      sortOrder: json['sortOrder'] ?? 0,
      minOrderPrice: (json['minOrderPrice'] ?? 0).toDouble(),
    );
  }
}
