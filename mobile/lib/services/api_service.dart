import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/catalog_item.dart';
import '../models/guidance_result.dart';
import '../models/health_unit.dart';
import '../models/symptom.dart';
import 'local_storage_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  Future<String> _getBaseUrl() async {
    final storage = await LocalStorageService.getInstance();
    final customUrl = storage.getCustomApiUrl();
    if (customUrl != null && customUrl.isNotEmpty) {
      return customUrl;
    }
    return ApiConstants.defaultBaseUrl;
  }

  /**
   * Obtém a lista de sintomas categorizados para a tela de seleção
   */
  Future<List<SymptomCategoryGroup>> fetchSymptoms() async {
    final baseUrl = await _getBaseUrl();
    final uri = Uri.parse('$baseUrl${ApiConstants.symptomsEndpoint}');

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body['success'] == true) {
          final categories = body['data']['categories'] as List<dynamic>;
          return categories
              .map((c) => SymptomCategoryGroup.fromJson(c as Map<String, dynamic>))
              .toList();
        }
      }
      throw Exception('Falha ao obter lista de sintomas do servidor.');
    } catch (e) {
      throw Exception('Não foi possível conectar ao servidor de orientação: $e');
    }
  }

  /**
   * Envia os sintomas para avaliação orientativa (sem retenção de dados)
   */
  Future<GuidanceResult> evaluateGuidance({
    required List<String> symptomIds,
    int? durationDays,
    double? latitude,
    double? longitude,
    double? radiusKm,
  }) async {
    final baseUrl = await _getBaseUrl();
    final uri = Uri.parse('$baseUrl${ApiConstants.evaluateGuidanceEndpoint}');

    final payload = {
      'symptomIds': symptomIds,
      if (durationDays != null) 'durationDays': durationDays,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radiusKm != null) 'radiusKm': radiusKm,
    };

    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body['success'] == true) {
          return GuidanceResult.fromJson(body['data'] as Map<String, dynamic>);
        }
      }
      throw Exception('Erro retornado pelo servidor ao avaliar sintomas.');
    } catch (e) {
      throw Exception('Não foi possível processar a orientação: $e');
    }
  }

  /**
   * Busca unidades de saúde próximas com coordenadas PostGIS
   */
  Future<List<HealthUnit>> fetchNearbyUnits({
    required double latitude,
    required double longitude,
    double radiusKm = 30,
    String? type,
    String? search,
  }) async {
    final baseUrl = await _getBaseUrl();
    final queryParams = {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'radiusKm': radiusKm.toString(),
      if (type != null && type.isNotEmpty && type != 'TODAS') 'type': type,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };

    final uri = Uri.parse('$baseUrl${ApiConstants.nearbyUnitsEndpoint}')
        .replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body['success'] == true) {
          final data = body['data'] as List<dynamic>;
          return data.map((u) => HealthUnit.fromJson(u as Map<String, dynamic>)).toList();
        }
      }
      throw Exception('Falha ao obter unidades de saúde próximas.');
    } catch (e) {
      throw Exception('Erro na consulta de unidades: $e');
    }
  }

  /**
   * Obtém detalhes completos de uma unidade específica (serviços e vacinas)
   */
  Future<HealthUnitDetail> fetchUnitDetail(String id) async {
    final baseUrl = await _getBaseUrl();
    final uri = Uri.parse('$baseUrl${ApiConstants.unitDetailEndpoint}/$id');

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body['success'] == true) {
          return HealthUnitDetail.fromJson(body['data'] as Map<String, dynamic>);
        }
      }
      throw Exception('Unidade não encontrada.');
    } catch (e) {
      throw Exception('Erro ao carregar detalhes da unidade: $e');
    }
  }

  /**
   * Lista todas as vacinas disponíveis
   */
  Future<List<VaccineItem>> fetchVaccines() async {
    final baseUrl = await _getBaseUrl();
    final uri = Uri.parse('$baseUrl${ApiConstants.vaccinesEndpoint}');

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body['success'] == true) {
          final data = body['data'] as List<dynamic>;
          return data.map((v) => VaccineItem.fromJson(v as Map<String, dynamic>)).toList();
        }
      }
      throw Exception('Falha ao listar vacinas.');
    } catch (e) {
      throw Exception('Erro ao buscar catálogo de vacinas: $e');
    }
  }

  /**
   * Lista unidades que possuem determinada vacina
   */
  Future<List<HealthUnit>> fetchUnitsByVaccine(String vaccineId) async {
    final baseUrl = await _getBaseUrl();
    final uri = Uri.parse('$baseUrl${ApiConstants.vaccinesEndpoint}/$vaccineId/units');

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body['success'] == true) {
          final units = body['data']['units'] as List<dynamic>;
          return units.map((u) => HealthUnit.fromJson(u as Map<String, dynamic>)).toList();
        }
      }
      throw Exception('Falha ao buscar unidades da vacina.');
    } catch (e) {
      throw Exception('Erro na busca de unidades por vacina: $e');
    }
  }

  /**
   * Lista todos os serviços do SUS
   */
  Future<List<ServiceItem>> fetchServices() async {
    final baseUrl = await _getBaseUrl();
    final uri = Uri.parse('$baseUrl${ApiConstants.servicesEndpoint}');

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body['success'] == true) {
          final data = body['data'] as List<dynamic>;
          return data.map((s) => ServiceItem.fromJson(s as Map<String, dynamic>)).toList();
        }
      }
      throw Exception('Falha ao listar serviços.');
    } catch (e) {
      throw Exception('Erro ao buscar serviços de saúde: $e');
    }
  }

  /**
   * Lista unidades que oferecem determinado serviço
   */
  Future<List<HealthUnit>> fetchUnitsByService(String serviceId) async {
    final baseUrl = await _getBaseUrl();
    final uri = Uri.parse('$baseUrl${ApiConstants.servicesEndpoint}/$serviceId/units');

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body['success'] == true) {
          final units = body['data']['units'] as List<dynamic>;
          return units.map((u) => HealthUnit.fromJson(u as Map<String, dynamic>)).toList();
        }
      }
      throw Exception('Falha ao buscar unidades do serviço.');
    } catch (e) {
      throw Exception('Erro na busca de unidades por serviço: $e');
    }
  }
}
