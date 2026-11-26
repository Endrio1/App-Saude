import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/health_unit.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';
import '../services/location_service.dart';
import '../widgets/disclaimer_banner.dart';
import '../widgets/emergency_card.dart';
import '../widgets/unit_card.dart';
import 'map_screen.dart';

/// Índices das abas do menu inferior (ver MainWrapperScreen em main.dart).
class AppTabs {
  static const int home = 0;
  static const int symptoms = 1;
  static const int units = 2;
  static const int catalog = 3;
  static const int settings = 4;
}

class HomeScreen extends StatefulWidget {
  /// Indica se a aba Início está visível (para recarregar o nome ao voltar).
  final bool isActive;

  /// Troca a aba do menu inferior.
  final ValueChanged<int> onNavigate;

  const HomeScreen({
    super.key,
    required this.onNavigate,
    this.isActive = true,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();

  String? _userName;
  bool _isLoadingUnits = true;
  String? _unitsError;
  List<HealthUnit> _units = [];
  UserLocation? _location;

  @override
  void initState() {
    super.initState();
    _loadName();
    _loadUnits();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Ao voltar para o Início (ex.: depois de editar o nome nas configurações)
    if (!oldWidget.isActive && widget.isActive) {
      _loadName();
    }
  }

  Future<void> _loadName() async {
    final storage = await LocalStorageService.getInstance();
    if (!mounted) return;
    setState(() => _userName = storage.getUserName());
  }

  Future<void> _loadUnits() async {
    setState(() {
      _isLoadingUnits = true;
      _unitsError = null;
    });

    try {
      _location = await LocationService.getCurrentLocation();
      final units = await _apiService.fetchNearbyUnits(
        latitude: _location!.latitude,
        longitude: _location!.longitude,
        radiusKm: 30,
      );

      units.sort((a, b) {
        final da = a.distanceKm ?? double.infinity;
        final db = b.distanceKm ?? double.infinity;
        return da.compareTo(db);
      });

      if (!mounted) return;
      setState(() {
        _units = units.take(3).toList();
        _isLoadingUnits = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _unitsError = 'Não foi possível carregar as unidades. Verifique a conexão com o servidor.';
        _isLoadingUnits = false;
      });
    }
  }

  void _openMap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MapScreen(
          preloadedUnits: _units.isNotEmpty ? _units : null,
          initialLocation: _location,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        color: AppTheme.primaryTeal,
        onRefresh: _loadUnits,
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            _buildHeader(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTheme.s16, AppTheme.s16, AppTheme.s16, AppTheme.s24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const EmergencyCard(),
                  const SizedBox(height: AppTheme.s24),
                  _sectionTitle('O que você precisa?'),
                  const SizedBox(height: AppTheme.s12),
                  _buildQuickActions(),
                  const SizedBox(height: AppTheme.s24),
                  _buildNearbyHeader(),
                  const SizedBox(height: AppTheme.s8),
                  _buildNearbyUnits(),
                  const SizedBox(height: AppTheme.s16),
                  _sectionTitle('Onde procurar atendimento?'),
                  const SizedBox(height: AppTheme.s12),
                  _buildCareGuide(),
                  const SizedBox(height: AppTheme.s20),
                  const DisclaimerBanner(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Cabeçalho com saudação personalizada (nome fica apenas no aparelho)
  // ---------------------------------------------------------------------------
  Widget _buildHeader(BuildContext context) {
    final hasName = _userName != null && _userName!.trim().isNotEmpty;
    final greeting = hasName ? 'Olá, ${_userName!.trim()}' : 'Olá!';

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primaryTealDark, AppTheme.primaryTeal],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppTheme.radiusXl)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppTheme.s16, AppTheme.s12, AppTheme.s8, AppTheme.s20),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd + 2),
                ),
                child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
              ),
              const SizedBox(width: AppTheme.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Como podemos ajudar hoje?',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Privacidade e configurações',
                onPressed: () => widget.onNavigate(AppTabs.settings),
                icon: const Icon(Icons.settings_outlined, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(text, style: Theme.of(context).textTheme.titleMedium);
  }

  // ---------------------------------------------------------------------------
  // Atalhos principais
  // ---------------------------------------------------------------------------
  Widget _buildQuickActions() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _ActionTile(
            icon: Icons.fact_check_outlined,
            label: 'Guia de\nSintomas',
            color: AppTheme.primaryTeal,
            background: AppTheme.primaryTealLight,
            onTap: () => widget.onNavigate(AppTabs.symptoms),
          ),
        ),
        const SizedBox(width: AppTheme.s12),
        Expanded(
          child: _ActionTile(
            icon: Icons.local_hospital_outlined,
            label: 'Unidades\nPróximas',
            color: AppTheme.secondaryBlue,
            background: AppTheme.secondaryBlueLight,
            onTap: () => widget.onNavigate(AppTabs.units),
          ),
        ),
        const SizedBox(width: AppTheme.s12),
        Expanded(
          child: _ActionTile(
            icon: Icons.vaccines_outlined,
            label: 'Vacinas e\nServiços',
            color: const Color(0xFF5E35B1),
            background: const Color(0xFFEDE7F6),
            onTap: () => widget.onNavigate(AppTabs.catalog),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Unidades próximas (dados reais da API)
  // ---------------------------------------------------------------------------
  Widget _buildNearbyHeader() {
    return Row(
      children: [
        Expanded(child: _sectionTitle('Unidades próximas')),
        TextButton(
          onPressed: () => widget.onNavigate(AppTabs.units),
          child: const Text('Ver todas'),
        ),
      ],
    );
  }

  Widget _buildNearbyUnits() {
    if (_isLoadingUnits) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppTheme.s32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_unitsError != null) {
      return _messageCard(
        icon: Icons.cloud_off_outlined,
        text: _unitsError!,
        actionLabel: 'Tentar novamente',
        onAction: _loadUnits,
      );
    }

    if (_units.isEmpty) {
      return _messageCard(
        icon: Icons.location_off_outlined,
        text: 'Nenhuma unidade encontrada por perto.',
        actionLabel: 'Buscar novamente',
        onAction: _loadUnits,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_location?.isDefaultFallback == true)
          Padding(
            padding: const EdgeInsets.only(bottom: AppTheme.s8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, size: 16, color: AppTheme.textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Localização indisponível. Mostrando unidades de uma região de referência.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ..._units.map((u) => UnitCard(unit: u)),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _openMap,
            icon: const Icon(Icons.map_outlined, size: 18),
            label: const Text('Ver no mapa'),
          ),
        ),
      ],
    );
  }

  Widget _messageCard({
    required IconData icon,
    required String text,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.s16),
        child: Column(
          children: [
            Icon(icon, size: 36, color: AppTheme.textMuted),
            const SizedBox(height: AppTheme.s8),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppTheme.s8),
            TextButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Guia visual: UBS x UPA x SAMU
  // ---------------------------------------------------------------------------
  Widget _buildCareGuide() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.s16),
        child: Column(
          children: const [
            _CareLevelRow(
              color: AppTheme.basicCareGreen,
              background: AppTheme.basicCareGreenLight,
              icon: Icons.home_work_outlined,
              title: 'UBS / Posto de Saúde',
              description: 'Sintomas leves, rotina, vacinas, pré-natal e acompanhamento de pressão e diabetes.',
            ),
            Divider(height: AppTheme.s24),
            _CareLevelRow(
              color: AppTheme.urgencyAmber,
              background: AppTheme.urgencyAmberLight,
              icon: Icons.access_time_filled_outlined,
              title: 'UPA 24 horas',
              description: 'Urgências sem risco imediato de vida: febre alta, fraturas, cortes e dor forte.',
            ),
            Divider(height: AppTheme.s24),
            _CareLevelRow(
              color: AppTheme.emergencyRed,
              background: AppTheme.emergencyRedLight,
              icon: Icons.emergency_outlined,
              title: 'SAMU 192',
              description: 'Risco de vida: dor no peito, falta de ar grave, desmaio, convulsão ou sinais de AVC.',
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surfaceWhite,
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.s8, vertical: AppTheme.s16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            border: Border.all(color: AppTheme.outline),
          ),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: AppTheme.s8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CareLevelRow extends StatelessWidget {
  final Color color;
  final Color background;
  final IconData icon;
  final String title;
  final String description;

  const _CareLevelRow({
    required this.color,
    required this.background,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: AppTheme.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
              ),
              const SizedBox(height: 2),
              Text(description, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
