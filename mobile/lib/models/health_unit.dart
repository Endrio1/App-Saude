import 'package:flutter/material.dart';

class HealthUnit {
  final String id;
  final String name;
  final String? tradeName;
  final String type; // UBS, UPA, HOSPITAL, POLICLINICA, CAPS, MATERNIDADE
  final String address;
  final String? number;
  final String neighborhood;
  final String city;
  final String state;
  final String? zipCode;
  final String? phone;
  final String? emergencyPhone;
  final String openingHours;
  final bool is24Hours;
  final double latitude;
  final double longitude;
  final double? distanceKm;

  HealthUnit({
    required this.id,
    required this.name,
    this.tradeName,
    required this.type,
    required this.address,
    this.number,
    required this.neighborhood,
    required this.city,
    required this.state,
    this.zipCode,
    this.phone,
    this.emergencyPhone,
    required this.openingHours,
    required this.is24Hours,
    required this.latitude,
    required this.longitude,
    this.distanceKm,
  });

  String get displayName => tradeName ?? name;

  String get formattedAddress {
    final numStr = number != null ? ', $number' : '';
    return '$address$numStr - $neighborhood, $city - $state';
  }

  String get typeLabel {
    switch (type) {
      case 'UBS':
        return 'UBS - Posto de Saúde';
      case 'UPA':
        return 'UPA 24 Horas';
      case 'HOSPITAL':
        return 'Hospital Municipal';
      case 'POLICLINICA':
        return 'Policlínica / Especialidades';
      case 'CAPS':
        return 'CAPS (Saúde Mental)';
      case 'MATERNIDADE':
        return 'Maternidade';
      default:
        return type;
    }
  }

  Color get typeColor {
    switch (type) {
      case 'UBS':
        return const Color(0xFF2E7D32); // Verde
      case 'UPA':
        return const Color(0xFFE65100); // Laranja
      case 'HOSPITAL':
        return const Color(0xFFC62828); // Vermelho
      default:
        return const Color(0xFF00796B);
    }
  }

  Color get typeBgColor {
    switch (type) {
      case 'UBS':
        return const Color(0xFFE8F5E9);
      case 'UPA':
        return const Color(0xFFFFF3E0);
      case 'HOSPITAL':
        return const Color(0xFFFFEBEE);
      default:
        return const Color(0xFFE0F2F1);
    }
  }

  factory HealthUnit.fromJson(Map<String, dynamic> json) {
    return HealthUnit(
      id: json['id'] as String,
      name: json['name'] as String,
      tradeName: json['tradeName'] as String?,
      type: json['type'] as String,
      address: json['address'] as String,
      number: json['number'] as String?,
      neighborhood: json['neighborhood'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      zipCode: json['zipCode'] as String?,
      phone: json['phone'] as String?,
      emergencyPhone: json['emergencyPhone'] as String?,
      openingHours: json['openingHours'] as String,
      is24Hours: json['is24Hours'] as bool? ?? false,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      distanceKm: json['distanceKm'] != null ? (json['distanceKm'] as num).toDouble() : null,
    );
  }
}

class UnitService {
  final String id;
  final String name;
  final String category;
  final String? description;
  final String? notes;

  UnitService({
    required this.id,
    required this.name,
    required this.category,
    this.description,
    this.notes,
  });

  factory UnitService.fromJson(Map<String, dynamic> json) {
    return UnitService(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      description: json['description'] as String?,
      notes: json['notes'] as String?,
    );
  }
}

class UnitVaccine {
  final String id;
  final String name;
  final String targetGroup;
  final String? description;
  final bool inStock;

  UnitVaccine({
    required this.id,
    required this.name,
    required this.targetGroup,
    this.description,
    required this.inStock,
  });

  factory UnitVaccine.fromJson(Map<String, dynamic> json) {
    return UnitVaccine(
      id: json['id'] as String,
      name: json['name'] as String,
      targetGroup: json['targetGroup'] as String,
      description: json['description'] as String?,
      inStock: json['inStock'] as bool? ?? true,
    );
  }
}

class HealthUnitDetail extends HealthUnit {
  final List<UnitService> services;
  final List<UnitVaccine> vaccines;

  HealthUnitDetail({
    required super.id,
    required super.name,
    super.tradeName,
    required super.type,
    required super.address,
    super.number,
    required super.neighborhood,
    required super.city,
    required super.state,
    super.zipCode,
    super.phone,
    super.emergencyPhone,
    required super.openingHours,
    required super.is24Hours,
    required super.latitude,
    required super.longitude,
    super.distanceKm,
    required this.services,
    required this.vaccines,
  });

  factory HealthUnitDetail.fromJson(Map<String, dynamic> json) {
    final rawServices = json['services'] as List<dynamic>? ?? [];
    final rawVaccines = json['vaccines'] as List<dynamic>? ?? [];

    return HealthUnitDetail(
      id: json['id'] as String,
      name: json['name'] as String,
      tradeName: json['tradeName'] as String?,
      type: json['type'] as String,
      address: json['address'] as String,
      number: json['number'] as String?,
      neighborhood: json['neighborhood'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      zipCode: json['zipCode'] as String?,
      phone: json['phone'] as String?,
      emergencyPhone: json['emergencyPhone'] as String?,
      openingHours: json['openingHours'] as String,
      is24Hours: json['is24Hours'] as bool? ?? false,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      distanceKm: json['distanceKm'] != null ? (json['distanceKm'] as num).toDouble() : null,
      services: rawServices.map((s) => UnitService.fromJson(s as Map<String, dynamic>)).toList(),
      vaccines: rawVaccines.map((v) => UnitVaccine.fromJson(v as Map<String, dynamic>)).toList(),
    );
  }
}
