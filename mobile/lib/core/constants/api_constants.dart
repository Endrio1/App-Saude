class ApiConstants {
  // Configuração padrão da URL da API (compatível com adb reverse USB no Android e localmente)
  static String get defaultBaseUrl {
    return 'http://127.0.0.1:3000/api';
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
