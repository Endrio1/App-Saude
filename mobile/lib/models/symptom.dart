class Symptom {
  final String id;
  final String name;
  final String category;
  final String severity; // 'EMERGENCY' | 'URGENT' | 'BASIC_CARE'
  final bool isRedFlag;
  final String description;
  final String adviceSnippet;

  Symptom({
    required this.id,
    required this.name,
    required this.category,
    required this.severity,
    required this.isRedFlag,
    required this.description,
    required this.adviceSnippet,
  });

  factory Symptom.fromJson(Map<String, dynamic> json) {
    return Symptom(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      severity: json['severity'] as String,
      isRedFlag: json['isRedFlag'] as bool? ?? false,
      description: json['description'] as String? ?? '',
      adviceSnippet: json['adviceSnippet'] as String? ?? '',
    );
  }
}

class SymptomCategoryGroup {
  final String category;
  final List<Symptom> items;

  SymptomCategoryGroup({
    required this.category,
    required this.items,
  });

  factory SymptomCategoryGroup.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return SymptomCategoryGroup(
      category: json['category'] as String,
      items: rawItems.map((i) => Symptom.fromJson(i as Map<String, dynamic>)).toList(),
    );
  }
}
