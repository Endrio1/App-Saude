import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _keyUserName = 'user_display_name';
  static const String _keyDisclaimerAccepted = 'has_accepted_disclaimer_v1';
  static const String _keySearchRadius = 'user_search_radius_km';
  static const String _keyCustomApiUrl = 'custom_api_url_override';

  static LocalStorageService? _instance;
  static SharedPreferences? _prefs;

  LocalStorageService._();

  static Future<LocalStorageService> getInstance() async {
    if (_instance == null) {
      _instance = LocalStorageService._();
      _prefs = await SharedPreferences.getInstance();
    }
    return _instance!;
  }

  // --- NOME PARA PERSONALIZAÇÃO LOCAL ---
  String? getUserName() {
    return _prefs?.getString(_keyUserName);
  }

  Future<bool> setUserName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return await removeUserName();
    }
    return await _prefs?.setString(_keyUserName, trimmed) ?? false;
  }

  Future<bool> removeUserName() async {
    return await _prefs?.remove(_keyUserName) ?? false;
  }

  // --- AVISO INFORMATIVO / DISCLAIMER INICIAL ---
  bool hasAcceptedDisclaimer() {
    return _prefs?.getBool(_keyDisclaimerAccepted) ?? false;
  }

  Future<bool> setDisclaimerAccepted(bool value) async {
    return await _prefs?.setBool(_keyDisclaimerAccepted, value) ?? false;
  }

  // --- PREFERÊNCIA DE RAIO DE BUSCA (KM) ---
  double getSearchRadius() {
    return _prefs?.getDouble(_keySearchRadius) ?? 20.0;
  }

  Future<bool> setSearchRadius(double radiusKm) async {
    return await _prefs?.setDouble(_keySearchRadius, radiusKm) ?? false;
  }

  // --- URL DA API CUSTOMIZADA (PARA TESTES EM REDE LOCAL) ---
  String? getCustomApiUrl() {
    return _prefs?.getString(_keyCustomApiUrl);
  }

  Future<bool> setCustomApiUrl(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      return await _prefs?.remove(_keyCustomApiUrl) ?? false;
    }
    return await _prefs?.setString(_keyCustomApiUrl, trimmed) ?? false;
  }

  // --- LIMPEZA TOTAL DE DADOS LOCAIS ---
  Future<bool> clearAllLocalData() async {
    return await _prefs?.clear() ?? false;
  }
}
