import 'package:geolocator/geolocator.dart';

class UserLocation {
  final double latitude;
  final double longitude;
  final bool isDefaultFallback;

  UserLocation({
    required this.latitude,
    required this.longitude,
    this.isDefaultFallback = false,
  });
}

class LocationService {
  // Coordenadas padrão de fallback (Região central de São Paulo / Praça da Sé)
  static const double fallbackLatitude = -23.55052;
  static const double fallbackLongitude = -46.633308;

  /**
   * Obtém a localização atual do usuário via GPS ou retorna as coordenadas padrão de teste
   */
  static Future<UserLocation> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return UserLocation(
          latitude: fallbackLatitude,
          longitude: fallbackLongitude,
          isDefaultFallback: true,
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return UserLocation(
            latitude: fallbackLatitude,
            longitude: fallbackLongitude,
            isDefaultFallback: true,
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return UserLocation(
          latitude: fallbackLatitude,
          longitude: fallbackLongitude,
          isDefaultFallback: true,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 7),
      );

      return UserLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        isDefaultFallback: false,
      );
    } catch (e) {
      // Fallback em caso de timeout ou emulador sem GPS configurado
      return UserLocation(
        latitude: fallbackLatitude,
        longitude: fallbackLongitude,
        isDefaultFallback: true,
      );
    }
  }
}
