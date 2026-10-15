import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/health_unit.dart';
import '../screens/unit_detail_screen.dart';

class UnitCard extends StatelessWidget {
  final HealthUnit unit;
  final VoidCallback? onTap;

  const UnitCard({
    super.key,
    required this.unit,
    this.onTap,
  });

  Future<void> _launchMaps(
    double? lat,
    double? lng,
    String label,
    String? address,
  ) async {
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
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap ??
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => UnitDetailScreen(unitId: unit.id, initialUnit: unit),
                ),
              );
            },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabeçalho: Tipo e Distância
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  const Spacer(),
                  if (unit.distanceKm != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.navigation, size: 12, color: Colors.blue.shade800),
                          const SizedBox(width: 4),
                          Text(
                            '${unit.distanceKm!.toStringAsFixed(1)} km',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.blue.shade900,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),

              // Nome da Unidade
              Text(
                unit.displayName,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
              if (unit.cnes != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: Text(
                    'CNES: ${unit.cnes}',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ),
              const SizedBox(height: 8),

              // Endereço
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.place_outlined, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      unit.formattedAddress,
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Horário
              if (unit.horarioFuncionamento != null)
                Row(
                  children: [
                    Icon(
                      unit.is24h ? Icons.all_inclusive : Icons.access_time,
                      size: 16,
                      color: unit.is24h ? Colors.green.shade700 : Colors.grey.shade600,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        unit.horarioFuncionamento!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: unit.is24h ? FontWeight.w600 : FontWeight.normal,
                          color: unit.is24h ? Colors.green.shade800 : Colors.grey.shade700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 12),

              // Botões de Ação Rápida
              Row(
                children: [
                  if (unit.telefone != null) ...[
                    OutlinedButton.icon(
                      onPressed: () => _callPhone(unit.telefone!),
                      icon: const Icon(Icons.call, size: 16),
                      label: const Text('Ligar', style: TextStyle(fontSize: 13)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if ((unit.latitude != null && unit.longitude != null) ||
                      (unit.endereco?.isNotEmpty ?? false))
                    ElevatedButton.icon(
                      onPressed: () => _launchMaps(
                        unit.latitude,
                        unit.longitude,
                        unit.displayName,
                        unit.endereco,
                      ),
                      icon: const Icon(Icons.directions, size: 16),
                      label: const Text('Como Chegar', style: TextStyle(fontSize: 13)),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  const Spacer(),
                  Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey.shade400),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
