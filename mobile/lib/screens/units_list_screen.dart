import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/health_unit.dart';
import '../services/location_service.dart';
import '../services/local_catalog_service.dart';
import '../widgets/disclaimer_banner.dart';
import '../widgets/unit_card.dart';
import 'map_screen.dart';

class UnitsListScreen extends StatefulWidget {
  final String? initialType;

  const UnitsListScreen({
    super.key,
    this.initialType,
  });

  @override
  State<UnitsListScreen> createState() => _UnitsListScreenState();
}

class _UnitsListScreenState extends State<UnitsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String? _errorMessage;
  List<HealthUnit> _units = [];

  String _selectedType = 'TODAS';
  UserLocation? _userLocation;

  final List<Map<String, String>> _typeFilters = [
    {'label': 'Todas', 'value': 'TODAS'},
    {'label': 'UBS (Posto)', 'value': 'UBS'},
    {'label': 'UPA 24h', 'value': 'UPA'},
    {'label': 'Hospitais', 'value': 'HOSPITAL'},
    {'label': 'Policlínica', 'value': 'POLICLINICA'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialType != null) {
      _selectedType = widget.initialType!;
    }
    _fetchUnits();
  }

  Future<void> _fetchUnits() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      _userLocation ??= await LocationService.getCurrentLocation();

      final catalog = LocalCatalogService.instance;
      final units = catalog.filterAndSort(
        await catalog.readUnits(),
        latitude: _userLocation!.latitude,
        longitude: _userLocation!.longitude,
        type: _selectedType,
        search: _searchController.text,
      );

      setState(() {
        _units = units;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Erro ao buscar unidades de saúde: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Unidades de Saúde'),
        actions: [
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Ver no Mapa',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MapScreen(
                    preloadedUnits: _units.isNotEmpty ? _units : null,
                    initialLocation: _userLocation,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar Lista',
            onPressed: _fetchUnits,
          ),
        ],
      ),
      body: Column(
        children: [
          // Campo de Busca
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por nome, bairro ou especialidade...',
                prefixIcon:
                    const Icon(Icons.search, color: AppTheme.primaryTeal),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _fetchUnits();
                        },
                      )
                    : null,
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppTheme.primaryTeal, width: 1.5),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              onSubmitted: (_) => _fetchUnits(),
            ),
          ),

          // Filtros de Tipo
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(bottom: 8),
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _typeFilters.length,
              itemBuilder: (context, index) {
                final filter = _typeFilters[index];
                final isSelected = _selectedType == filter['value'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(filter['label']!),
                    selected: isSelected,
                    selectedColor: AppTheme.primaryTealLight,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected
                          ? AppTheme.primaryTealDark
                          : Colors.grey.shade800,
                    ),
                    onSelected: (selected) {
                      setState(() {
                        _selectedType = filter['value']!;
                      });
                      _fetchUnits();
                    },
                  ),
                );
              },
            ),
          ),

          // Banner Compacto de Orientação Legal
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: DisclaimerBanner(isCompact: true),
          ),

          // Lista de Unidades
          Expanded(
            child: _isLoading
                ? const Center(
                    child:
                        CircularProgressIndicator(color: AppTheme.primaryTeal))
                : _errorMessage != null
                    ? _buildErrorView()
                    : _units.isEmpty
                        ? _buildEmptyView()
                        : RefreshIndicator(
                            color: AppTheme.primaryTeal,
                            onRefresh: _fetchUnits,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _units.length,
                              itemBuilder: (context, index) {
                                return UnitCard(unit: _units[index]);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off_outlined,
                size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              'Nenhuma unidade encontrada',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Tente ajustar o termo de busca ou selecionar outro tipo de unidade.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                _searchController.clear();
                setState(() => _selectedType = 'TODAS');
                _fetchUnits();
              },
              child: const Text('Limpar Filtros'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                size: 48, color: AppTheme.emergencyRed),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Erro desconhecido',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _fetchUnits,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar Novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
