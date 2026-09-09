import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/catalog_item.dart';
import '../models/health_unit.dart';
import '../services/api_service.dart';
import '../widgets/disclaimer_banner.dart';
import '../widgets/unit_card.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> with SingleTickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  late TabController _tabController;

  bool _isLoadingVaccines = true;
  bool _isLoadingServices = true;
  List<VaccineItem> _vaccines = [];
  List<ServiceItem> _services = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadVaccines();
    _loadServices();
  }

  Future<void> _loadVaccines() async {
    try {
      final data = await _apiService.fetchVaccines();
      setState(() {
        _vaccines = data;
        _isLoadingVaccines = false;
      });
    } catch (_) {
      setState(() => _isLoadingVaccines = false);
    }
  }

  Future<void> _loadServices() async {
    try {
      final data = await _apiService.fetchServices();
      setState(() {
        _services = data;
        _isLoadingServices = false;
      });
    } catch (_) {
      setState(() => _isLoadingServices = false);
    }
  }

  void _showUnitsModal({
    required BuildContext context,
    required String title,
    required Future<List<HealthUnit>> future,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          expand: false,
          builder: (ctx, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Unidades que disponibilizam este item:',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: FutureBuilder<List<HealthUnit>>(
                      future: future,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(color: AppTheme.primaryTeal),
                          );
                        }
                        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                          return const Center(
                            child: Text('Nenhuma unidade cadastrada para este item no momento.'),
                          );
                        }
                        final units = snapshot.data!;
                        return ListView.builder(
                          controller: scrollController,
                          itemCount: units.length,
                          itemBuilder: (c, idx) => UnitCard(unit: units[idx]),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vacinas e Serviços SUS'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.vaccines), text: 'Vacinas'),
            Tab(icon: Icon(Icons.medical_services), text: 'Serviços'),
          ],
        ),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: DisclaimerBanner(isCompact: true),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildVaccinesTab(),
                _buildServicesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVaccinesTab() {
    if (_isLoadingVaccines) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal));
    }
    if (_vaccines.isEmpty) {
      return const Center(child: Text('Nenhuma vacina carregada no momento.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _vaccines.length,
      itemBuilder: (context, index) {
        final vac = _vaccines[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEDE7F6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.vaccines, color: Color(0xFF5E35B1)),
            ),
            title: Text(
              vac.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  'Público-alvo: ${vac.targetGroup}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
                if (vac.description != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    vac.description!,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  'Disponível em ${vac.availableUnitsCount} postos',
                  style: const TextStyle(fontSize: 11, color: AppTheme.primaryTeal, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () {
              _showUnitsModal(
                context: context,
                title: 'Onde tomar: ${vac.name}',
                future: _apiService.fetchUnitsByVaccine(vac.id),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildServicesTab() {
    if (_isLoadingServices) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal));
    }
    if (_services.isEmpty) {
      return const Center(child: Text('Nenhum serviço carregado no momento.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _services.length,
      itemBuilder: (context, index) {
        final serv = _services[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryTealLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.medical_services_outlined, color: AppTheme.primaryTeal),
            ),
            title: Text(
              serv.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    serv.category,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade800),
                  ),
                ),
                if (serv.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    serv.description!,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  'Ofertado em ${serv.availableUnitsCount} unidades',
                  style: const TextStyle(fontSize: 11, color: AppTheme.primaryTeal, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 14),
            onTap: () {
              _showUnitsModal(
                context: context,
                title: 'Onde encontrar: ${serv.name}',
                future: _apiService.fetchUnitsByService(serv.id),
              );
            },
          ),
        );
      },
    );
  }
}
