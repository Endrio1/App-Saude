import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../core/theme/app_theme.dart';
import '../models/health_unit.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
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
  final MapController _mapController = MapController();
  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  String? _errorMessage;
  List<HealthUnit> _units = [];
  UserLocation? _userLocation;
  HealthUnit? _selectedUnit;
  String _selectedType = 'TODAS';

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
      _userLocation = widget.initialLocation ?? await LocationService.getCurrentLocation();

      if (widget.preloadedUnits != null && widget.preloadedUnits!.isNotEmpty) {
        setState(() {
          _units = widget.preloadedUnits!;
          _isLoading = false;
        });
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

  Future<void> _fetchUnits() async {
    if (_userLocation == null) return;
    try {
      final units = await _apiService.fetchNearbyUnits(
        latitude: _userLocation!.latitude,
        longitude: _userLocation!.longitude,
        radiusKm: 30.0,
        type: _selectedType,
      );
      setState(() {
        _units = units;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao buscar unidades: $e';
        _isLoading = false;
      });
    }
  }

  void _recenterOnUser() {
    if (_userLocation == null) return;
    _mapController.move(
      LatLng(_userLocation!.latitude, _userLocation!.longitude),
      14.0,
    );
  }

  void _onMarkerTap(HealthUnit unit) {
    setState(() => _selectedUnit = unit);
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
                border: Border.all(color: unit.typeColor.withOpacity(0.3)),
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
                  const Icon(Icons.near_me, size: 14, color: AppTheme.primaryTeal),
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
            if (unit.is24Hours) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.check_circle, size: 14, color: Colors.green.shade700),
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
            ] else ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      unit.openingHours,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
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
    ).whenComplete(() => setState(() => _selectedUnit = null));
  }

  List<Marker> _buildMarkers() {
    final markers = <Marker>[];

    // Marcador do usuário
    if (_userLocation != null) {
      markers.add(
        Marker(
          point: LatLng(_userLocation!.latitude, _userLocation!.longitude),
          width: 44,
          height: 44,
          child: const _UserLocationMarker(),
        ),
      );
    }

    // Marcadores das unidades
    final filtered = _selectedType == 'TODAS'
        ? _units
        : _units.where((u) => u.type == _selectedType).toList();

    for (final unit in filtered) {
      final isSelected = _selectedUnit?.id == unit.id;
      markers.add(
        Marker(
          point: LatLng(unit.latitude, unit.longitude),
          width: isSelected ? 52 : 44,
          height: isSelected ? 52 : 44,
          child: GestureDetector(
            onTap: () => _onMarkerTap(unit),
            child: _UnitMarker(unit: unit, isSelected: isSelected),
          ),
        ),
      );
    }

    return markers;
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
            onPressed: _fetchUnits,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal))
          : _errorMessage != null && _userLocation == null
              ? _buildErrorView()
              : Stack(
                  children: [
                    // Mapa Principal
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _userLocation != null
                            ? LatLng(_userLocation!.latitude, _userLocation!.longitude)
                            : const LatLng(-23.55, -46.63),
                        initialZoom: 13.5,
                        onTap: (_, __) => setState(() => _selectedUnit = null),
                      ),
                      children: [
                        // Camada de tiles com visual limpo e moderno, inspirado em mapas urbanos
                        TileLayer(
                          urlTemplate: 'https://tiles.openfreemap.org/styles/liberty/{z}/{x}/{y}.png',
                          userAgentPackageName: 'br.sus.app_saude',
                          maxZoom: 19,
                        ),
                        // Camada de marcadores
                        MarkerLayer(
                          markers: _buildMarkers(),
                        ),
                      ],
                    ),

                    // Filtros de tipo (topo)
                    Positioned(
                      top: 8,
                      left: 8,
                      right: 8,
                      child: _buildFilterChips(),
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
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.12),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.location_on, size: 16, color: AppTheme.primaryTeal),
                            const SizedBox(width: 4),
                            Text(
                              '${_units.length} unidades',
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
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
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
                  color: isSelected ? AppTheme.primaryTealDark : Colors.grey.shade800,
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
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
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
          _legendItem(color: AppTheme.secondaryBlue, label: 'Você', isUser: true),
        ],
      ),
    );
  }

  Widget _legendItem({required Color color, required String label, bool isUser = false}) {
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
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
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
            const Icon(Icons.location_off_outlined, size: 64, color: AppTheme.emergencyRed),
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
    _mapController.dispose();
    super.dispose();
  }
}

// Widget de marcador de unidade de saúde
class _UnitMarker extends StatelessWidget {
  final HealthUnit unit;
  final bool isSelected;

  const _UnitMarker({required this.unit, this.isSelected = false});

  IconData get _icon {
    switch (unit.type) {
      case 'UBS':
        return Icons.local_hospital;
      case 'UPA':
        return Icons.emergency;
      case 'HOSPITAL':
        return Icons.hotel;
      default:
        return Icons.medical_services;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = isSelected ? 52.0 : 44.0;
    return SizedBox(
      width: size,
      height: size,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: isSelected ? 40 : 34,
            height: isSelected ? 40 : 34,
            decoration: BoxDecoration(
              color: unit.typeColor,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: isSelected ? 3 : 2),
              boxShadow: [
                BoxShadow(
                  color: unit.typeColor.withOpacity(0.5),
                  blurRadius: isSelected ? 10 : 6,
                  spreadRadius: isSelected ? 2 : 0,
                ),
              ],
            ),
            child: Icon(
              _icon,
              color: Colors.white,
              size: isSelected ? 20 : 17,
            ),
          ),
          // Ponta do pino
          CustomPaint(
            size: const Size(10, 6),
            painter: _PinTipPainter(color: unit.typeColor),
          ),
        ],
      ),
    );
  }
}

// Widget de marcador do usuário (ponto azul pulsante visual)
class _UserLocationMarker extends StatelessWidget {
  const _UserLocationMarker();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Círculo externo (halo)
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.secondaryBlue.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
        ),
        // Círculo interno
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: AppTheme.secondaryBlue,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: AppTheme.secondaryBlue.withOpacity(0.5),
                blurRadius: 8,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Painter para a ponta triangular do pino
class _PinTipPainter extends CustomPainter {
  final Color color;
  const _PinTipPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
