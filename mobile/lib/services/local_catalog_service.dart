import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/api_constants.dart';
import '../models/health_unit.dart';
import 'local_storage_service.dart';

/// Persists the municipal catalog on-device and refreshes it conditionally.
class LocalCatalogService {
  LocalCatalogService._();
  static final LocalCatalogService instance = LocalCatalogService._();
  static const _unitsKey = 'santarem_units_catalog_v1';
  static const _etagKey = 'santarem_units_etag_v1';
  static const _bundledCatalogPath = 'assets/santarem_units.json';

  Future<List<HealthUnit>> readUnits() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_unitsKey);
    if (raw != null) {
      try {
        final cachedRows = jsonDecode(raw) as List<dynamic>;
        if (cachedRows.isNotEmpty) {
          final rows = await _mergeBundledCoordinates(cachedRows);
          final normalized = jsonEncode(rows);
          if (normalized != raw) await prefs.setString(_unitsKey, normalized);
          return rows
              .map(HealthUnit.fromJson)
              .toList();
        }
      } catch (_) {
        // Replace a damaged or empty cache with the bundled Santarém catalog.
      }
    }

    final rows = await _readBundledRows();
    await prefs.setString(_unitsKey, jsonEncode(rows));
    return rows.map(HealthUnit.fromJson).toList();
  }

  Future<List<Map<String, dynamic>>> _readBundledRows() async {
    final bundled = await rootBundle.loadString(_bundledCatalogPath);
    final decoded = jsonDecode(bundled) as List<dynamic>;
    return decoded.map((row) => Map<String, dynamic>.from(row as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> _mergeBundledCoordinates(
    List<dynamic> rows,
  ) async {
    final bundledRows = await _readBundledRows();
    final bundledByCnes = {
      for (final row in bundledRows) row['cnes'].toString(): row,
    };
    return rows.map((rawRow) {
      final row = Map<String, dynamic>.from(rawRow as Map);
      final cnes = row['cnes']?.toString();
      final bundled = cnes == null ? null : bundledByCnes[cnes];
      final fallbackLatitude = bundled?['latitude'];
      final fallbackLongitude = bundled?['longitude'];
      if ((row['latitude'] == null || row['longitude'] == null) &&
          fallbackLatitude != null &&
          fallbackLongitude != null) {
        row['latitude'] = fallbackLatitude;
        row['longitude'] = fallbackLongitude;
      }
      return row;
    }).toList();
  }

  Future<List<HealthUnit>> refresh() async {
    final preferences = await SharedPreferences.getInstance();
    final oldUnits = await readUnits();
    try {
      final localSettings = await LocalStorageService.getInstance();
      final baseUrl =
          localSettings.getCustomApiUrl() ?? ApiConstants.defaultBaseUrl;
      final headers = <String, String>{};
      final etag = preferences.getString(_etagKey);
      if (etag != null) headers['If-None-Match'] = etag;
      final response = await http
          .get(Uri.parse('$baseUrl/units/catalog'), headers: headers)
          .timeout(const Duration(seconds: 12));
      if (response.statusCode == 304) return oldUnits;
      if (response.statusCode != 200) return oldUnits;

      final body =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      if (body['success'] != true) return oldUnits;
      final responseRows = body['data'] as List<dynamic>;
      if (responseRows.isEmpty) return oldUnits;
      final rows = await _mergeBundledCoordinates(responseRows);
      final encoded = jsonEncode(rows);
      await preferences.setString(_unitsKey, encoded);
      final newEtag = response.headers['etag'];
      if (newEtag != null) await preferences.setString(_etagKey, newEtag);
      return rows.map(HealthUnit.fromJson).toList();
    } catch (_) {
      return oldUnits;
    }
  }

  Future<HealthUnitDetail?> readUnitDetail(int id) async {
    final rows = await readUnits();
    for (final row in rows) {
      if (row.id != id) continue;
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_unitsKey);
      if (raw == null) return null;
      final decoded = jsonDecode(raw) as List<dynamic>;
      final json = decoded
          .cast<Map<String, dynamic>>()
          .firstWhere((item) => item['id'] == id);
      return HealthUnitDetail.fromJson(json);
    }
    return null;
  }

  List<HealthUnit> filterAndSort(
    List<HealthUnit> units, {
    required double latitude,
    required double longitude,
    String type = 'TODAS',
    String search = '',
  }) {
    final query = search.trim().toLowerCase();
    final result = units.where((unit) {
      final unitType = (unit.tipo ?? '').toUpperCase();
      final matchesType = type == 'TODAS' ||
          unitType == type.toUpperCase() ||
          (type == 'UBS' &&
              {'USF', 'CENTRO_DE_SAUDE', 'POSTO_DE_SAUDE'}
                  .contains(unitType)) ||
          (type == 'UPA' && unit.is24h);
      final matchesSearch = query.isEmpty ||
          '${unit.nome} ${unit.bairro ?? ''} ${unit.endereco ?? ''}'
              .toLowerCase()
              .contains(query);
      return matchesType && matchesSearch;
    }).map((unit) {
      final distance = unit.latitude == null || unit.longitude == null
          ? null
          : _distance(latitude, longitude, unit.latitude!, unit.longitude!);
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
    }).toList();
    result.sort((a, b) => (a.distanceKm ?? double.infinity)
        .compareTo(b.distanceKm ?? double.infinity));
    return result;
  }

  double _distance(double lat1, double lon1, double lat2, double lon2) {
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
