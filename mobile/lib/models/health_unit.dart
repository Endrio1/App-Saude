import 'package:flutter/material.dart';

class HealthUnit {
  final int id;
  final String? cnes;
  final String nome;
  final String? tipo; // UBS, UPA, HOSPITAL, POLICLINICA, CAPS, MATERNIDADE
  final String? endereco;
  final String? bairro;
  final String? cep;
  final String? telefone;
  final String? horarioFuncionamento;
  final bool is24h;
  final double? latitude;
  final double? longitude;
  final double? distanceKm;

  HealthUnit({
    required this.id,
    this.cnes,
    required this.nome,
    this.tipo,
    this.endereco,
    this.bairro,
    this.cep,
    this.telefone,
    this.horarioFuncionamento,
    this.is24h = false,
    this.latitude,
    this.longitude,
    this.distanceKm,
  });

  String get displayName => nome;

  String get formattedAddress {
    final parts = <String>[];
    if (endereco != null && endereco!.isNotEmpty) parts.add(endereco!);
    if (bairro != null && bairro!.isNotEmpty) parts.add(bairro!);
    if (cep != null && cep!.isNotEmpty) parts.add('CEP: $cep');
    return parts.isNotEmpty ? parts.join(' - ') : 'Endereço não informado';
  }

  String get typeLabel {
    switch (tipo) {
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
        return tipo ?? 'Unidade de Saúde';
    }
  }

  Color get typeColor {
    switch (tipo) {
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
    switch (tipo) {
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
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      cnes: json['cnes'] as String?,
      nome: json['nome'] as String,
      tipo: json['tipo'] as String?,
      endereco: json['endereco'] as String?,
      bairro: json['bairro'] as String?,
      cep: json['cep'] as String?,
      telefone: json['telefone'] as String?,
      horarioFuncionamento: json['horarioFuncionamento'] as String?,
      is24h: json['is24h'] as bool? ?? false,
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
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
    super.cnes,
    required super.nome,
    super.tipo,
    super.endereco,
    super.bairro,
    super.cep,
    super.telefone,
    super.horarioFuncionamento,
    super.is24h,
    super.latitude,
    super.longitude,
    super.distanceKm,
    required this.services,
    required this.vaccines,
  });

  factory HealthUnitDetail.fromJson(Map<String, dynamic> json) {
    final rawServices = json['services'] as List<dynamic>? ?? [];
    final rawVaccines = json['vaccines'] as List<dynamic>? ?? [];

    return HealthUnitDetail(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      cnes: json['cnes'] as String?,
      nome: json['nome'] as String,
      tipo: json['tipo'] as String?,
      endereco: json['endereco'] as String?,
      bairro: json['bairro'] as String?,
      cep: json['cep'] as String?,
      telefone: json['telefone'] as String?,
      horarioFuncionamento: json['horarioFuncionamento'] as String?,
      is24h: json['is24h'] as bool? ?? false,
      latitude: json['latitude'] != null ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
      distanceKm: json['distanceKm'] != null ? (json['distanceKm'] as num).toDouble() : null,
      services: rawServices.map((s) => UnitService.fromJson(s as Map<String, dynamic>)).toList(),
      vaccines: rawVaccines.map((v) => UnitVaccine.fromJson(v as Map<String, dynamic>)).toList(),
    );
  }
}
