import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConstants {
  // Configuração inteligente de host conforme a plataforma em execução
  static String get defaultBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    }
    try {
      if (Platform.isAndroid) {
        // 10.0.2.2 é o alias padrão do Android Emulator para o localhost da máquina host
        return 'http://10.0.2.2:3000/api';
      } else if (Platform.isIOS) {
        return 'http://localhost:3000/api';
      }
    } catch (_) {
      // Fallback
    }
    return 'http://localhost:3000/api';
  }

  // Endpoints da API
  static const String symptomsEndpoint = '/guidance/symptoms';
  static const String evaluateGuidanceEndpoint = '/guidance/evaluate';
  static const String nearbyUnitsEndpoint = '/units/nearby';
  static const String unitDetailEndpoint = '/units'; // /units/:id
  static const String vaccinesEndpoint = '/catalog/vaccines';
  static const String servicesEndpoint = '/catalog/services';

  // Contatos de Emergência do Brasil
  static const String samuPhone = '192';
  static const String bombeirosPhone = '193';
  static const String policiaPhone = '190';
  static const String disqueSaudePhone = '136'; // Ouvidoria Geral do SUS
}
