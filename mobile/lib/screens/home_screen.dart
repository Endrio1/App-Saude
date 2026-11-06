import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/health_unit.dart';
import '../services/location_service.dart';
import '../services/local_catalog_service.dart';
import 'map_screen.dart';
import 'profile_screen.dart';
import 'symptoms_selection_screen.dart';
import 'unit_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Completer<GoogleMapController> _mapController = Completer();
  final TextEditingController _searchController = TextEditingController();

  UserLocation? _userLocation;
  List<HealthUnit> _units = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadNearbyUnits();
  }

  Future<void> _loadNearbyUnits() async {
    try {
      final location = await LocationService.getCurrentLocation();
      final catalog = LocalCatalogService.instance;
      final units = catalog.filterAndSort(
        await catalog.readUnits(),
        latitude: location.latitude,
        longitude: location.longitude,
      );

      if (!mounted) return;

      setState(() {
        _userLocation = location;
        _units = units;
        _isLoading = false;
      });

      await _focusMapOnLocation(location);

      // Mostra o cache imediatamente e atualiza-o em segundo plano ao abrir o app.
      unawaited(catalog.refresh().then((fresh) {
        if (!mounted) return;
        final sorted = catalog.filterAndSort(
          fresh,
          latitude: location.latitude,
          longitude: location.longitude,
        );
        setState(() => _units = sorted);
      }));
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Não foi possível carregar as UBS próximas: $e';
        _isLoading = false;
      });
    }
  }

  Set<Marker> _buildMarkers() {
    final markers = <Marker>{};

    if (_userLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('user_location'),
          position: LatLng(_userLocation!.latitude, _userLocation!.longitude),
          icon:
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: const InfoWindow(title: 'Sua localização'),
        ),
      );
    }

    for (final unit in _visibleUnits) {
      if (unit.latitude == null || unit.longitude == null) continue;
      final t = unit.tipo?.toUpperCase() ?? '';
      final color = (t == 'UPA' || unit.is24h)
          ? BitmapDescriptor.hueOrange
          : (t == 'HOSPITAL'
              ? BitmapDescriptor.hueRed
              : BitmapDescriptor.hueGreen);
      markers.add(
        Marker(
          markerId: MarkerId(unit.id.toString()),
          position: LatLng(unit.latitude!, unit.longitude!),
          icon: BitmapDescriptor.defaultMarkerWithHue(color),
          infoWindow: InfoWindow(
            title: unit.displayName,
            snippet: unit.distanceKm != null
                ? '${unit.distanceKm!.toStringAsFixed(1)} km de você'
                : null,
          ),
          onTap: () {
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
        ),
      );
    }

    return markers;
  }

  Future<void> _focusMapOnLocation(UserLocation location) async {
    if (!_mapController.isCompleted || !mounted) return;
    final controller = await _mapController.future;
    if (!mounted) return;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(location.latitude, location.longitude),
        14.5,
      ),
    );
  }

  Future<void> _focusOnUser() async {
    final location = await LocationService.getCurrentLocation();
    if (!mounted) return;

    setState(() {
      _userLocation = location;
    });

    await _focusMapOnLocation(location);
  }

  List<HealthUnit> get _visibleUnits {
    final query = _normalizeSearchText(_searchController.text);
    if (query.isEmpty) return _units;

    return _units.where((unit) {
      final searchableText = _normalizeSearchText(
        '${unit.displayName} ${unit.typeLabel} ${unit.tipo ?? ''} '
        '${unit.is24h ? '24h 24 horas' : ''} ${unit.bairro ?? ''} '
        '${unit.endereco ?? ''} ${unit.cep ?? ''}',
      );
      final queryTerms = query.split(RegExp(r'\s+'));
      return queryTerms.every((term) => searchableText.contains(term));
    }).toList();
  }

  String _normalizeSearchText(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[áàâãä]'), 'a')
        .replaceAll(RegExp(r'[éèêë]'), 'e')
        .replaceAll(RegExp(r'[íìîï]'), 'i')
        .replaceAll(RegExp(r'[óòôõö]'), 'o')
        .replaceAll(RegExp(r'[úùûü]'), 'u')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      body: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: const CameraPosition(
                target: LatLng(-2.4431, -54.7086),
                zoom: 13.5,
              ),
              markers: _buildMarkers(),
              // A posição do usuário é desenhada pelo próprio app; não deixe
              // o SDK esconder o mapa quando a permissão de GPS for negada.
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              compassEnabled: false,
              mapToolbarEnabled: false,
              onMapCreated: (controller) {
                if (!_mapController.isCompleted) {
                  _mapController.complete(controller);
                }
                final location = _userLocation;
                if (location != null) {
                  unawaited(_focusMapOnLocation(location));
                }
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'App Saúde',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.notifications_none_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 54,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 16),
                        const Icon(
                          Icons.search,
                          color: Color(0xFF4B5563),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            textInputAction: TextInputAction.search,
                            decoration: const InputDecoration(
                              hintText: 'Buscar UBS ou UPA',
                              border: InputBorder.none,
                              isCollapsed: true,
                            ),
                            onChanged: (_) => setState(() {}),
                            onSubmitted: (_) =>
                                FocusScope.of(context).unfocus(),
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            tooltip: 'Limpar busca',
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _locationChip('Perto de mim', true),
                      const SizedBox(width: 10),
                      _filterChip('UBS', false),
                      const SizedBox(width: 10),
                      _filterChip('UPA', false),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 18,
            bottom: 130,
            child: FloatingActionButton(
              onPressed: _focusOnUser,
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF0F5E56),
              elevation: 6,
              mini: true,
              child: const Icon(Icons.my_location_rounded),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 88,
            child: SizedBox(
              height: 360,
              child: DraggableScrollableSheet(
                initialChildSize: 0.44,
                minChildSize: 0.28,
                maxChildSize: 0.7,
                snap: true,
                builder: (context, scrollController) {
                  return _nearbyUnitsSheet(scrollController);
                },
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 88,
              padding: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MapScreen(),
                          ),
                        );
                      },
                      child: _navItem('Mapa', Icons.map_rounded, true),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SymptomsSelectionScreen(),
                          ),
                        );
                      },
                      child: _navItem(
                          'Sintomas', Icons.medical_services_rounded, false),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        );
                      },
                      child: _navItem('Perfil', Icons.person_rounded, false),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _nearbyUnitsSheet(ScrollController scrollController) {
    final visibleUnits = _visibleUnits;
    final isSearching = _searchController.text.trim().isNotEmpty;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 42,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
            child: Row(
              children: [
                Text(
                  isSearching ? 'Resultados da busca' : 'Unidades próximas',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MapScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('Mapa'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF0F5E56),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF0F5E56),
                    ),
                  )
                : _errorMessage != null
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFF4B5563),
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                    : visibleUnits.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                isSearching
                                    ? 'Nenhuma unidade encontrada para essa busca.'
                                    : 'Nenhuma unidade de saúde encontrada.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                            itemCount: isSearching
                                ? visibleUnits.length
                                : math.min(visibleUnits.length, 10).toInt(),
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final unit = visibleUnits[index];
                              final statusLabel =
                                  unit.is24h ? '24 HORAS' : 'ABERTA';
                              final statusColor = unit.is24h
                                  ? const Color(0xFFF5852F)
                                  : const Color(0xFF1B9C73);

                              return InkWell(
                                onTap: () {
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
                                borderRadius: BorderRadius.circular(18),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: const Color(0xFFE5E7EB)),
                                    borderRadius: BorderRadius.circular(18),
                                    color: Colors.white,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 54,
                                        height: 54,
                                        decoration: BoxDecoration(
                                          color: unit.tipo == 'UPA'
                                              ? const Color(0xFFFFF1E7)
                                              : const Color(0xFFE3F7F0),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: Icon(
                                          Icons.local_hospital_rounded,
                                          color: unit.tipo == 'UPA'
                                              ? const Color(0xFFF5852F)
                                              : const Color(0xFF0F5E56),
                                          size: 28,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    unit.displayName,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: Color(0xFF1F2937),
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                    vertical: 5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        statusColor.withValues(
                                                            alpha: 0.12),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                  ),
                                                  child: Text(
                                                    statusLabel,
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: statusColor,
                                                      letterSpacing: 0.3,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.location_on_rounded,
                                                  size: 16,
                                                  color: Color(0xFF6B7280),
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  unit.distanceKm != null
                                                      ? '${unit.distanceKm!.toStringAsFixed(1)} km'
                                                      : 'Próximo',
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: Color(0xFF4B5563),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              unit.bairro ?? '',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF6B7280),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        size: 26,
                                        color: Color(0xFF6B7280),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  static Widget _locationChip(String label, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: active
            ? const Color(0xFF0F5E56)
            : Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: active
              ? const Color(0xFF0F5E56)
              : Colors.white.withValues(alpha: 0.24),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.gps_fixed_rounded,
            size: 16,
            color: Colors.white,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _filterChip(String label, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: active
            ? const Color(0xFF0F5E56)
            : Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.24),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            active ? Icons.check_rounded : Icons.add_rounded,
            size: 16,
            color: Colors.white,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _navItem(String label, IconData icon, bool selected) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 28,
          height: 4,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF0F5E56) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 8),
        Icon(
          icon,
          size: 26,
          color: selected ? const Color(0xFF0F5E56) : const Color(0xFF6B7280),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? const Color(0xFF0F5E56) : const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }
}
