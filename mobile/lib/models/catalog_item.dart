class VaccineItem {
  final String id;
  final String name;
  final String targetGroup;
  final String? description;
  final int availableUnitsCount;

  VaccineItem({
    required this.id,
    required this.name,
    required this.targetGroup,
    this.description,
    required this.availableUnitsCount,
  });

  factory VaccineItem.fromJson(Map<String, dynamic> json) {
    return VaccineItem(
      id: json['id'] as String,
      name: json['name'] as String,
      targetGroup: json['targetGroup'] as String,
      description: json['description'] as String?,
      availableUnitsCount: json['availableUnitsCount'] as int? ?? 0,
    );
  }
}

class ServiceItem {
  final String id;
  final String name;
  final String category;
  final String? description;
  final int availableUnitsCount;

  ServiceItem({
    required this.id,
    required this.name,
    required this.category,
    this.description,
    required this.availableUnitsCount,
  });

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      description: json['description'] as String?,
      availableUnitsCount: json['availableUnitsCount'] as int? ?? 0,
    );
  }
}
