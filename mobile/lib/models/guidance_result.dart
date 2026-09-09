import 'package:flutter/material.dart';
import 'health_unit.dart';

class GuidanceBadge {
  final String text;
  final Color color;
  final Color bgColor;

  GuidanceBadge({
    required this.text,
    required this.color,
    required this.bgColor,
  });

  factory GuidanceBadge.fromJson(Map<String, dynamic> json) {
    Color parseHex(String hex) {
      final clean = hex.replaceAll('#', '');
      return Color(int.parse('FF$clean', radix: 16));
    }

    return GuidanceBadge(
      text: json['text'] as String? ?? '',
      color: parseHex(json['color'] as String? ?? '#FFFFFF'),
      bgColor: parseHex(json['bgColor'] as String? ?? '#00796B'),
    );
  }
}

class SymptomSummaryItem {
  final String id;
  final String name;
  final String category;
  final String adviceSnippet;
  final bool isRedFlag;

  SymptomSummaryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.adviceSnippet,
    required this.isRedFlag,
  });

  factory SymptomSummaryItem.fromJson(Map<String, dynamic> json) {
    return SymptomSummaryItem(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      adviceSnippet: json['adviceSnippet'] as String? ?? '',
      isRedFlag: json['isRedFlag'] as bool? ?? false,
    );
  }
}

class GuidanceResult {
  final String level; // 'EMERGENCY' | 'URGENCY' | 'BASIC_CARE'
  final GuidanceBadge badge;
  final String title;
  final String subtitle;
  final String explanation;
  final String recommendedFacilityType;
  final String? emergencyPhoneShortcut;
  final List<SymptomSummaryItem> selectedSymptomsSummary;
  final List<String> practicalGuidelines;
  final List<String> whatToBring;
  final String disclaimer;
  final List<HealthUnit> recommendedUnits;

  GuidanceResult({
    required this.level,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.explanation,
    required this.recommendedFacilityType,
    this.emergencyPhoneShortcut,
    required this.selectedSymptomsSummary,
    required this.practicalGuidelines,
    required this.whatToBring,
    required this.disclaimer,
    required this.recommendedUnits,
  });

  bool get isEmergency => level == 'EMERGENCY';
  bool get isUrgency => level == 'URGENCY';
  bool get isBasicCare => level == 'BASIC_CARE';

  factory GuidanceResult.fromJson(Map<String, dynamic> json) {
    final rawBadge = json['badge'] as Map<String, dynamic>? ?? {};
    final rawSymptoms = json['selectedSymptomsSummary'] as List<dynamic>? ?? [];
    final rawGuidelines = json['practicalGuidelines'] as List<dynamic>? ?? [];
    final rawWhatToBring = json['whatToBring'] as List<dynamic>? ?? [];
    final rawUnits = json['recommendedUnits'] as List<dynamic>? ?? [];

    return GuidanceResult(
      level: json['level'] as String,
      badge: GuidanceBadge.fromJson(rawBadge),
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      explanation: json['explanation'] as String,
      recommendedFacilityType: json['recommendedFacilityType'] as String,
      emergencyPhoneShortcut: json['emergencyPhoneShortcut'] as String?,
      selectedSymptomsSummary:
          rawSymptoms.map((s) => SymptomSummaryItem.fromJson(s as Map<String, dynamic>)).toList(),
      practicalGuidelines: rawGuidelines.map((g) => g.toString()).toList(),
      whatToBring: rawWhatToBring.map((w) => w.toString()).toList(),
      disclaimer: json['disclaimer'] as String,
      recommendedUnits:
          rawUnits.map((u) => HealthUnit.fromJson(u as Map<String, dynamic>)).toList(),
    );
  }
}
