class ApiConstants {
  /// Permite sobrescrever via `--dart-define=API_BASE_URL=https://sua-api-na-aws/api`
  /// Caso não seja informado, usa o endereço padrão abaixo.
  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api', // Troque pelo IP/Domínio da AWS quando subir o backend
  );

  static String get defaultBaseUrl {
    return _envBaseUrl;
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
