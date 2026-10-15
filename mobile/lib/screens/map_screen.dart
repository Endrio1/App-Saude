import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../core/theme/app_theme.dart';
import '../models/health_unit.dart';
import '../services/location_service.dart';
import '../services/local_catalog_service.dart';
import 'unit_detail_screen.dart';

class MapScreen extends StatefulWidget {
  /// Lista opcional de unidades pré-carregadas (vinda da UnitsListScreen).
  final List<HealthUnit>? preloadedUnits;

  /// Posição inicial opcional (ex.: centrar em uma unidade específica).
  final UserLocation? initialLocation;

  const MapScreen({
    super.key,
    this.preloadedUnits,
    this.initialLocation,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _mapController = Completer<GoogleMapController>();

  bool _isLoading = true;
  String? _errorMessage;
  List<HealthUnit> _units = [];
  UserLocation? _userLocation;
  String _selectedType = 'TODAS';

  int get _locatedUnitsCount => _units
      .where((unit) => unit.latitude != null && unit.longitude != null)
      .length;

  int get _unlocatedUnitsCount => _units.length - _locatedUnitsCount;

  final List<Map<String, String>> _typeFilters = [
    {'label': 'Todas', 'value': 'TODAS'},
    {'label': 'UBS', 'value': 'UBS'},
    {'label': 'UPA 24h', 'value': 'UPA'},
    {'label': 'Hospitais', 'value': 'HOSPITAL'},
  ];

  @override
  void initState() {
    super.initState();
    _initMap();
  }

  Future<void> _initMap() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      _userLocation =
          widget.initialLocation ?? await LocationService.getCurrentLocation();

      if (widget.preloadedUnits != null && widget.preloadedUnits!.isNotEmpty) {
        final catalog = LocalCatalogService.instance;
        final units = catalog.filterAndSort(
          widget.preloadedUnits!,
          latitude: _userLocation!.latitude,
          longitude: _userLocation!.longitude,
        );
        setState(() {
          _units = units;
          _isLoading = false;
          _errorMessage = null;
        });
        unawaited(_focusMapOnUnits());
      } else {
        await _fetchUnits();
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Não foi possível obter a localização: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchUnits({bool forceRefresh = false}) async {
    if (!mounted) return;
    final showLoading = _units.isEmpty;
    setState(() {
      _isLoading = showLoading;
      _errorMessage = null;
    });

    final catalog = LocalCatalogService.instance;
    try {
      final cachedUnits = await catalog.readUnits();
      final sourceUnits = forceRefresh || cachedUnits.isEmpty
          ? await catalog.refresh()
          : cachedUnits;
      final location = _userLocation ??
          UserLocation(
            latitude: LocationService.fallbackLatitude,
            longitude: LocationService.fallbackLongitude,
            isDefaultFallback: true,
          );
      final units = catalog.filterAndSort(
        sourceUnits,
        latitude: location.latitude,
        longitude: location.longitude,
      );
      if (!mounted) return;
      setState(() {
        _units = units;
        _isLoading = false;
        _errorMessage =
            units.isEmpty ? 'O catálogo de unidades está vazio.' : null;
      });
      await _focusMapOnUnits();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Não foi possível carregar as unidades: $e';
      });
    }
  }

  Future<void> _focusMapOnUnits() async {
    if (!_mapController.isCompleted || !mounted) return;
    final located = _units
        .where((unit) => unit.latitude != null && unit.longitude != null)
        .toList();
    final controller = await _mapController.future;
    if (!mounted) return;

    if (located.isEmpty) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(const LatLng(-2.4431, -54.7086), 10.5),
      );
      return;
    }

    var minLatitude = located.first.latitude!;
    var maxLatitude = minLatitude;
    var minLongitude = located.first.longitude!;
    var maxLongitude = minLongitude;
    for (final unit in located.skip(1)) {
      minLatitude = math.min(minLatitude, unit.latitude!).toDouble();
      maxLatitude = math.max(maxLatitude, unit.latitude!).toDouble();
      minLongitude = math.min(minLongitude, unit.longitude!).toDouble();
      maxLongitude = math.max(maxLongitude, unit.longitude!).toDouble();
    }

    if (minLatitude == maxLatitude && minLongitude == maxLongitude) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(minLatitude, minLongitude), 13.5),
      );
      return;
    }

    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLatitude, minLongitude),
          northeast: LatLng(maxLatitude, maxLongitude),
        ),
        56,
      ),
    );
  }

  Future<void> _recenterOnUser() async {
    final location = await LocationService.getCurrentLocation();
    if (!mounted) return;

    setState(() {
      _userLocation = location;
    });

    final controller = await _mapController.future;
    controller.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(location.latitude, location.longitude),
        14.0,
      ),
    );
  }

  void _onMarkerTap(HealthUnit unit) {
    _showUnitBottomSheet(unit);
  }

  void _showUnitBottomSheet(HealthUnit unit) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Badge de tipo
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: unit.typeBgColor,
                borderRadius: BorderRadius.circular(8),
                border:
                    Border.all(color: unit.typeColor.withValues(alpha: 0.3)),
              ),
              child: Text(
                unit.typeLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: unit.typeColor,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Nome
            Text(
              unit.displayName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 4),

            // Endereço
            Row(
              children: [
                Icon(Icons.place, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    unit.formattedAddress,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (unit.distanceKm != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.near_me,
                      size: 14, color: AppTheme.primaryTeal),
                  const SizedBox(width: 4),
                  Text(
                    '${unit.distanceKm!.toStringAsFixed(1)} km de você',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.primaryTeal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
            if (unit.is24h) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.check_circle,
                      size: 14, color: Colors.green.shade700),
                  const SizedBox(width: 4),
                  Text(
                    'Aberto 24 horas',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ] else if (unit.horarioFuncionamento != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.access_time,
                      size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      unit.horarioFuncionamento!,
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),

            // Botão Ver Detalhes
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => UnitDetailScreen(
                        unitId: unit.id,
                        initialUnit: unit,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.info_outline),
                label: const Text('Ver Detalhes da Unidade'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Set<Marker> _buildMarkers() {
    final markers = <Marker>{};

    // Marcador do usuário (padrão azul)
    if (_userLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('user_location'),
          position: LatLng(_userLocation!.latitude, _userLocation!.longitude),
          infoWindow: const InfoWindow(title: 'Você'),
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
      );
    }

    // Marcadores das unidades (só as que têm coordenadas)
    final filtered = _selectedType == 'TODAS'
        ? _units
        : _units.where((u) {
            final t = u.tipo?.toUpperCase() ?? '';
            if (_selectedType == 'UBS') {
              return t == 'UBS' ||
                  t == 'USF' ||
                  t == 'CENTRO_DE_SAUDE' ||
                  t == 'POSTO_DE_SAUDE';
            } else if (_selectedType == 'UPA') {
              return t == 'UPA' || u.is24h;
            } else if (_selectedType == 'HOSPITAL') {
              return t == 'HOSPITAL';
            }
            return t == _selectedType;
          }).toList();

    for (final unit in filtered) {
      if (unit.latitude == null || unit.longitude == null) continue;
      final hue = _markerHueForType(unit.tipo, unit.is24h);
      markers.add(
        Marker(
          markerId: MarkerId('unit_${unit.id}'),
          position: LatLng(unit.latitude!, unit.longitude!),
          icon: BitmapDescriptor.defaultMarkerWithHue(hue),
          onTap: () => _onMarkerTap(unit),
        ),
      );
    }

    return markers;
  }

  double _markerHueForType(String? tipo, bool is24h) {
    final t = tipo?.toUpperCase() ?? '';
    if (t == 'UPA' || (is24h && t != 'HOSPITAL')) {
      return BitmapDescriptor.hueOrange;
    } else if (t == 'HOSPITAL') {
      return BitmapDescriptor.hueRed;
    } else if (t == 'SAMU') {
      return BitmapDescriptor.hueRose;
    } else if (t == 'CAPS' || t == 'CENTRO_DE_REFERENCIA') {
      return BitmapDescriptor.hueViolet;
    } else {
      // UBS, USF, CENTRO_DE_SAUDE, POSTO_DE_SAUDE
      return BitmapDescriptor.hueGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa de Unidades'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
            onPressed: () => _fetchUnits(forceRefresh: true),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryTeal))
          : _errorMessage != null && _userLocation == null
              ? _buildErrorView()
              : Stack(
                  children: [
                    // Mapa Principal - Google Maps
                    GoogleMap(
                      initialCameraPosition: const CameraPosition(
                        target: LatLng(-2.4431, -54.7086),
                        zoom: 9.5,
                      ),
                      myLocationEnabled: false,
                      myLocationButtonEnabled: false,
                      zoomControlsEnabled: false,
                      onMapCreated: (controller) {
                        if (!_mapController.isCompleted) {
                          _mapController.complete(controller);
                        }
                        unawaited(_focusMapOnUnits());
                      },
                      markers: _buildMarkers(),
                    ),

                    // Filtros de tipo (topo)
                    Positioned(
                      top: 8,
                      left: 8,
                      right: 8,
                      child: _buildFilterChips(),
                    ),

                    if (_units.isNotEmpty)
                      Positioned(
                        top: 68,
                        left: 12,
                        right: 12,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              '$_locatedUnitsCount unidades têm posição no mapa. '
                              '${_unlocatedUnitsCount > 0 ? '$_unlocatedUnitsCount ainda não têm coordenadas confirmadas; abra a ficha e pesquise o endereço no Google Maps. ' : ''}'
                              'Confira o endereço antes de sair.',
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade800),
                            ),
                          ),
                        ),
                      ),

                    if (_units.isEmpty)
                      Positioned(
                        top: 68,
                        left: 12,
                        right: 12,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _errorMessage ??
                                        'Nenhuma unidade foi carregada para o mapa.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      _fetchUnits(forceRefresh: true),
                                  child: const Text('Tentar novamente'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // Legenda (canto inferior esquerdo - acima do contador)
                    Positioned(
                      bottom: 80,
                      left: 12,
                      child: _buildLegend(),
                    ),

                    // Contador de unidades no mapa
                    Positioned(
                      bottom: 24,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.location_on,
                                size: 16, color: AppTheme.primaryTeal),
                            const SizedBox(width: 4),
                            Text(
                              '$_locatedUnitsCount posições disponíveis',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryTealDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Botão de recentrar (canto inferior direito)
                    Positioned(
                      bottom: 24,
                      right: 16,
                      child: FloatingActionButton(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.primaryTeal,
                        tooltip: 'Minha Localização',
                        onPressed: _recenterOnUser,
                        child: const Icon(Icons.my_location),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: _typeFilters.map((filter) {
            final isSelected = _selectedType == filter['value'];
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: FilterChip(
                label: Text(filter['label']!),
                selected: isSelected,
                selectedColor: AppTheme.primaryTealLight,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? AppTheme.primaryTealDark
                      : Colors.grey.shade800,
                ),
                onSelected: (_) {
                  setState(() => _selectedType = filter['value']!);
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _legendItem(color: const Color(0xFF2E7D32), label: 'UBS (Posto)'),
          const SizedBox(height: 4),
          _legendItem(color: const Color(0xFFE65100), label: 'UPA 24h'),
          const SizedBox(height: 4),
          _legendItem(color: const Color(0xFFC62828), label: 'Hospital'),
          const SizedBox(height: 4),
          _legendItem(color: AppTheme.primaryTeal, label: 'Outros'),
          const SizedBox(height: 4),
          _legendItem(
              color: AppTheme.secondaryBlue, label: 'Você', isUser: true),
        ],
      ),
    );
  }

  Widget _legendItem(
      {required Color color, required String label, bool isUser = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: isUser ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: isUser ? null : BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off_outlined,
                size: 64, color: AppTheme.emergencyRed),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'Erro ao carregar o mapa',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _initMap,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar Novamente'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // GoogleMapController is managed by the framework; no synchronous dispose needed here.
    super.dispose();
  }
}
