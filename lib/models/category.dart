class Category {
  final String id;
  final String nameBn;
  final String nameEn;
  final String icon;

  Category({
    required this.id,
    required this.nameBn,
    required this.nameEn,
    required this.icon,
  });

  factory Category.fromMap(Map<String, dynamic> map, String id) {
    return Category(
      id: id,
      nameBn: map['nameBn'] ?? '',
      nameEn: map['nameEn'] ?? '',
      icon: map['icon'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'nameBn': nameBn, 'nameEn': nameEn, 'icon': icon};
  }
}
