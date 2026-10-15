import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';

import '../models/guidance_result.dart';
import '../models/health_unit.dart';
import '../models/symptom.dart';

class LocalGuidanceService {
  static List<SymptomCategoryGroup>? _catalog;

  Future<List<SymptomCategoryGroup>> loadCatalog() async {
    if (_catalog != null) return _catalog!;
    final raw = jsonDecode(await rootBundle.loadString('assets/symptoms.json'))
        as List<dynamic>;
    final grouped = <String, List<Symptom>>{};
    for (final row in raw.cast<Map<String, dynamic>>()) {
      final symptom = Symptom.fromJson(row);
      grouped.putIfAbsent(symptom.category, () => []).add(symptom);
    }
    _catalog = grouped.entries
        .map((entry) =>
            SymptomCategoryGroup(category: entry.key, items: entry.value))
        .toList();
    return _catalog!;
  }

  Future<GuidanceResult> evaluate({
    required List<String> symptomIds,
    required List<HealthUnit> units,
    required double latitude,
    required double longitude,
  }) async {
    final allSymptoms =
        (await loadCatalog()).expand((group) => group.items).toList();
    final selected =
        allSymptoms.where((item) => symptomIds.contains(item.id)).toList();
    final emergency =
        selected.any((item) => item.isRedFlag || item.severity == 'EMERGENCY');
    final urgent = selected.any((item) => item.severity == 'URGENT');
    final level = emergency ? 'EMERGENCY' : (urgent ? 'URGENCY' : 'BASIC_CARE');

    final types = emergency
        ? const {'HOSPITAL', 'UPA'}
        : urgent
            ? const {'UPA', 'HOSPITAL'}
            : const {
                'UBS',
                'USF',
                'CENTRO_DE_SAUDE',
                'POSTO_DE_SAUDE',
                'POLICLINICA'
              };
    final candidates = units.where((unit) {
      final type = (unit.tipo ?? '').toUpperCase();
      return types.contains(type) ||
          (urgent && unit.is24h && type != 'HOSPITAL');
    }).map((unit) {
      final distance = unit.latitude == null || unit.longitude == null
          ? null
          : _distanceKm(latitude, longitude, unit.latitude!, unit.longitude!);
      return HealthUnit(
        id: unit.id,
        cnes: unit.cnes,
        nome: unit.nome,
        tipo: unit.tipo,
        endereco: unit.endereco,
        bairro: unit.bairro,
        cep: unit.cep,
        telefone: unit.telefone,
        horarioFuncionamento: unit.horarioFuncionamento,
        is24h: unit.is24h,
        latitude: unit.latitude,
        longitude: unit.longitude,
        distanceKm: distance,
      );
    }).toList()
      ..sort((a, b) => (a.distanceKm ?? double.infinity)
          .compareTo(b.distanceKm ?? double.infinity));

    final badgeText = emergency
        ? 'EMERGÊNCIA MÉDICA'
        : urgent
            ? 'URGÊNCIA (UPA 24H)'
            : 'ATENÇÃO BÁSICA (UBS)';
    final color = emergency
        ? 0xFFD32F2F
        : urgent
            ? 0xFFE65100
            : 0xFF2E7D32;
    final guidelines = emergency
        ? [
            'Ligue para o SAMU 192 imediatamente.',
            'Não tente dirigir se houver tontura, dor no peito ou fraqueza súbita.',
            'Mantenha a pessoa em repouso enquanto aguarda ajuda.'
          ]
        : urgent
            ? [
                'Procure uma UPA 24 horas.',
                'Se houver piora brusca, falta de ar intensa ou perda de consciência, ligue 192.'
              ]
            : [
                'Procure uma UBS para avaliação e acompanhamento.',
                'Se houver piora importante, procure uma UPA 24 horas.'
              ];

    return GuidanceResult(
      level: level,
      badge: GuidanceBadge(
          text: badgeText,
          color: const Color(0xFFFFFFFF),
          bgColor: Color(color)),
      title: emergency
          ? 'Atendimento Imediato Necessário'
          : urgent
              ? 'Atendimento de Urgência Recomendado'
              : 'Atendimento na Unidade Básica de Saúde (UBS)',
      subtitle: emergency
          ? 'Sinais de alarme grave detectados'
          : urgent
              ? 'Procure avaliação nas próximas horas'
              : 'Orientação informativa para cuidados de rotina',
      explanation: emergency
          ? 'Os sintomas selecionados incluem sinais de alerta. Procure ajuda de emergência e ligue para o SAMU 192.'
          : urgent
              ? 'Os sintomas selecionados podem precisar de avaliação rápida em uma unidade de urgência.'
              : 'Os sintomas selecionados são compatíveis com avaliação na atenção básica, conforme as informações disponíveis.',
      recommendedFacilityType: emergency
          ? 'SAMU 192 / Hospital'
          : urgent
              ? 'UPA 24h / Hospital'
              : 'UBS / Posto de Saúde',
      emergencyPhoneShortcut: emergency || urgent ? '192' : null,
      selectedSymptomsSummary: selected
          .map((item) => SymptomSummaryItem(
                id: item.id,
                name: item.name,
                category: item.category,
                adviceSnippet: item.adviceSnippet,
                isRedFlag: item.isRedFlag,
              ))
          .toList(),
      practicalGuidelines: guidelines,
      whatToBring: const [
        'Documento oficial com foto',
        'Cartão SUS ou CPF',
        'Receitas de medicamentos de uso contínuo'
      ],
      disclaimer:
          'Orientação educativa e informativa. Não constitui diagnóstico nem substitui avaliação de profissional de saúde. Em caso de emergência, ligue 192 (SAMU).',
      recommendedUnits: candidates.take(8).toList(),
    );
  }

  double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const radius = 6371.0;
    final dLat = (lat2 - lat1) * math.pi / 180;
    final dLon = (lon2 - lon1) * math.pi / 180;
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1 * math.pi / 180) *
            math.cos(lat2 * math.pi / 180) *
            math.pow(math.sin(dLon / 2), 2);
    return radius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }
}
