import 'dart:ui' as ui;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_theme.dart';
import '../models/health_unit.dart';
import '../services/location_service.dart';
import '../services/local_catalog_service.dart';
import 'map_screen.dart';

class UnitDetailScreen extends StatefulWidget {
  final int unitId;
  final HealthUnit? initialUnit;

  const UnitDetailScreen({
    super.key,
    required this.unitId,
    this.initialUnit,
  });

  @override
  State<UnitDetailScreen> createState() => _UnitDetailScreenState();
}

class _UnitDetailScreenState extends State<UnitDetailScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  HealthUnitDetail? _unitDetail;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      final detail =
          await LocalCatalogService.instance.readUnitDetail(widget.unitId);
      setState(() {
        _unitDetail = detail;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage =
            'Os detalhes desta unidade ainda não estão disponíveis no catálogo local.';
        _isLoading = false;
      });
    }
  }

  Future<void> _launchMaps(double? lat, double? lng, String label, String? address) async {
    final query = lat != null && lng != null
        ? '$lat,$lng (${Uri.encodeComponent(label)})'
        : Uri.encodeComponent('$label ${address ?? ''} Santarém PA');
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  Future<void> _callPhone(String phone) async {
    final clean = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final uri = Uri.parse('tel:$clean');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final unit = _unitDetail ?? widget.initialUnit;

    return Scaffold(
      appBar: AppBar(
        title: Text(unit?.displayName ?? 'Detalhes da Unidade'),
      ),
      body: _isLoading && unit == null
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryTeal))
          : unit == null
              ? Center(child: Text(_errorMessage ?? 'Unidade não encontrada'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Card
                      _buildHeaderCard(unit),
                      const SizedBox(height: 16),

                      // Mini-Mapa da Unidade (só se tiver coordenadas)
                      if (unit.latitude != null && unit.longitude != null) ...[
                        _buildMiniMap(unit),
                        const SizedBox(height: 16),
                      ],

                      // Botões de Ação
                      Row(
                        children: [
                          if (unit.telefone != null) ...[
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => _callPhone(unit.telefone!),
                                icon: const Icon(Icons.call),
                                label: const Text('Ligar'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryTeal,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          if ((unit.latitude != null && unit.longitude != null) ||
                              (unit.endereco?.isNotEmpty ?? false))
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _launchMaps(
                                  unit.latitude, unit.longitude, unit.displayName, unit.endereco,
                                ),
                                icon: const Icon(Icons.directions),
                                label: const Text('Rota'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.primaryTeal,
                                  side: const BorderSide(
                                      color: AppTheme.primaryTeal),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Endereço e Horário
                      _buildInfoSection(unit),
                      const SizedBox(height: 20),

                      // Seção de Serviços
                      _buildServicesSection(),
                      const SizedBox(height: 20),

                      // Seção de Vacinas
                      _buildVaccinesSection(),
                      const SizedBox(height: 20),

                      // Aviso informativo de atualização
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info_outline,
                                size: 18, color: Colors.grey.shade700),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'A disponibilidade de vacinas e serviços pode variar conforme a demanda diária e o estoque do município. O aplicativo não realiza agendamentos ou reservas.',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade700,
                                    height: 1.3),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }

  Widget _buildMiniMap(HealthUnit unit) {
    final unitLatLng = LatLng(unit.latitude!, unit.longitude!);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MapScreen(
              preloadedUnits: [unit],
              initialLocation: UserLocation(
                latitude: unit.latitude!,
                longitude: unit.longitude!,
              ),
            ),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            SizedBox(
              height: 180,
              child: GoogleMap(
                initialCameraPosition:
                    CameraPosition(target: unitLatLng, zoom: 15.5),
                zoomControlsEnabled: false,
                myLocationEnabled: false,
                scrollGesturesEnabled: false,
                zoomGesturesEnabled: false,
                rotateGesturesEnabled: false,
                tiltGesturesEnabled: false,
                onMapCreated: (_) {},
                markers: {
                  Marker(
                    markerId: MarkerId('unit_${unit.id}'),
                    position: unitLatLng,
                    infoWindow: InfoWindow(title: unit.displayName),
                  ),
                },
              ),
            ),
            // Overlay "Toque para expandir"
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.55),
                      Colors.transparent
                    ],
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.open_in_full, size: 14, color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      'Toque para abrir o mapa completo',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(HealthUnit unit) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
              const Spacer(),
              if (unit.is24h)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle,
                          size: 12, color: Colors.green.shade700),
                      const SizedBox(width: 4),
                      Text(
                        'Aberto 24h',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade800,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            unit.displayName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E293B),
            ),
          ),
          if (unit.cnes != null)
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                'CNES: ${unit.cnes}',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(HealthUnit unit) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informações de Atendimento',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),

          // Endereço
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.place, size: 20, color: AppTheme.primaryTeal),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Endereço',
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold)),
                    Text(unit.formattedAddress,
                        style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),

          // Horário
          if (unit.horarioFuncionamento != null) ...[
            const Divider(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.access_time,
                    size: 20, color: AppTheme.primaryTeal),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Horário de Funcionamento',
                          style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold)),
                      Text(unit.horarioFuncionamento!,
                          style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
          ],

          if (unit.telefone != null) ...[
            const Divider(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.phone, size: 20, color: AppTheme.primaryTeal),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Telefone da Unidade',
                          style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold)),
                      Text(unit.telefone!,
                          style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildServicesSection() {
    final services = _unitDetail?.services ?? [];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.medical_services_outlined,
                  color: AppTheme.primaryTeal, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Serviços Ofertados',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              if (_isLoading)
                const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
              else
                Text('${services.length} disponíveis',
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
          const SizedBox(height: 12),
          if (!_isLoading && services.isEmpty)
            Text('Nenhum serviço registrado nesta unidade.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13))
          else
            ...services.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline,
                        size: 16, color: AppTheme.basicCareGreen),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.name,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600)),
                          if (s.notes != null)
                            Text(s.notes!,
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.amber.shade900)),
                        ],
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

  Widget _buildVaccinesSection() {
    final vaccines = _unitDetail?.vaccines ?? [];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.vaccines_outlined,
                  color: Color(0xFF5E35B1), size: 20),
              const SizedBox(width: 8),
              const Text(
                'Vacinas na Unidade',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              if (!_isLoading)
                Text('${vaccines.length} itens',
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
          const SizedBox(height: 12),
          if (!_isLoading && vaccines.isEmpty)
            Text(
              'Esta unidade não possui sala de vacinação cadastrada (comum em UPAs e Hospitais de Trauma).',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: vaccines.map((v) {
                return Chip(
                  avatar: Icon(
                    Icons.shield,
                    size: 14,
                    color: v.inStock ? AppTheme.primaryTeal : Colors.grey,
                  ),
                  label: Text(v.name, style: const TextStyle(fontSize: 12)),
                  backgroundColor: v.inStock
                      ? AppTheme.primaryTealLight
                      : Colors.grey.shade100,
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

// Painter para a ponta triangular do pino do mini-mapa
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
