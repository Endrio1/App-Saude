import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/symptom.dart';
import '../services/location_service.dart';
import '../services/local_catalog_service.dart';
import '../services/local_guidance_service.dart';
import '../widgets/disclaimer_banner.dart';
import 'guidance_result_screen.dart';

class SymptomsSelectionScreen extends StatefulWidget {
  const SymptomsSelectionScreen({super.key});

  @override
  State<SymptomsSelectionScreen> createState() =>
      _SymptomsSelectionScreenState();
}

class _SymptomsSelectionScreenState extends State<SymptomsSelectionScreen> {
  final LocalGuidanceService _localGuidance = LocalGuidanceService();

  bool _isLoading = true;
  String? _errorMessage;
  List<SymptomCategoryGroup> _categories = [];
  final Set<String> _selectedSymptomIds = {};
  int _selectedDurationDays = 1;

  @override
  void initState() {
    super.initState();
    _loadSymptoms();
  }

  Future<void> _loadSymptoms() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final categories = await _localGuidance.loadCatalog();
      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage =
            'Não foi possível carregar a lista de sintomas incluída no aplicativo.';
        _isLoading = false;
      });
    }
  }

  void _toggleSymptom(String id) {
    setState(() {
      if (_selectedSymptomIds.contains(id)) {
        _selectedSymptomIds.remove(id);
      } else {
        _selectedSymptomIds.add(id);
      }
    });
  }

  Future<void> _submitEvaluation() async {
    if (_selectedSymptomIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Por favor, selecione ao menos um sintoma para orientar.'),
          backgroundColor: AppTheme.urgencyAmber,
        ),
      );
      return;
    }

    // Mostra indicador de carregamento
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: AppTheme.primaryTeal),
                SizedBox(height: 16),
                Text('Analisando diretrizes de atendimento...',
                    style: TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final loc = await LocationService.getCurrentLocation();

      final units = await LocalCatalogService.instance.readUnits();
      final result = await _localGuidance.evaluate(
        symptomIds: _selectedSymptomIds.toList(),
        units: units,
        latitude: loc.latitude,
        longitude: loc.longitude,
      );

      if (!mounted) return;
      Navigator.pop(context); // Fecha dialog de loading

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => GuidanceResultScreen(result: result),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Fecha dialog de loading

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao processar orientação: $e'),
          backgroundColor: AppTheme.emergencyRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Indicar sintomas'),
        actions: [
          if (_selectedSymptomIds.isNotEmpty)
            TextButton(
              onPressed: () => setState(() => _selectedSymptomIds.clear()),
              child:
                  const Text('Limpar', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryTeal))
          : _errorMessage != null
              ? _buildErrorState()
              : Column(
                  children: [
                    // Aviso informativo no topo
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: DisclaimerBanner(isCompact: true),
                    ),

                    // Lista de categorias e sintomas
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        children: [
                          const SizedBox(height: 4),
                          const Text(
                            'Marque os sintomas que você está apresentando:',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Sintomas marcados em vermelho indicam sinais de emergência imediata.',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade700),
                          ),
                          const SizedBox(height: 12),

                          // Categorias expansíveis
                          ..._categories
                              .map((group) => _buildCategoryCard(group)),

                          const SizedBox(height: 16),

                          // Duração dos sintomas
                          _buildDurationSelector(),

                          const SizedBox(height: 80), // Espaço para botão fixo
                        ],
                      ),
                    ),
                  ],
                ),
      bottomSheet: _buildBottomBar(),
    );
  }

  Widget _buildCategoryCard(SymptomCategoryGroup group) {
    final hasRedFlags = group.items.any((s) => s.isRedFlag);
    final countSelectedInGroup =
        group.items.where((s) => _selectedSymptomIds.contains(s.id)).length;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: hasRedFlags
              ? AppTheme.emergencyRed.withValues(alpha: 0.4)
              : Colors.grey.shade200,
          width: hasRedFlags ? 1.5 : 1,
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded:
              hasRedFlags, // Deixa aberto o grupo de emergências por padrão
          leading: Icon(
            hasRedFlags ? Icons.warning_amber_rounded : Icons.folder_outlined,
            color: hasRedFlags ? AppTheme.emergencyRed : AppTheme.primaryTeal,
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  group.category,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: hasRedFlags
                        ? AppTheme.emergencyRed
                        : const Color(0xFF1E293B),
                  ),
                ),
              ),
              if (countSelectedInGroup > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTeal,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$countSelectedInGroup',
                    style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          children:
              group.items.map((symptom) => _buildSymptomItem(symptom)).toList(),
        ),
      ),
    );
  }

  Widget _buildSymptomItem(Symptom symptom) {
    final isSelected = _selectedSymptomIds.contains(symptom.id);

    return Container(
      decoration: BoxDecoration(
        color: isSelected
            ? (symptom.isRedFlag
                ? AppTheme.emergencyRedLight
                : AppTheme.primaryTealLight)
            : Colors.transparent,
        border: Border(top: BorderSide(color: Colors.grey.shade100)),
      ),
      child: CheckboxListTile(
        value: isSelected,
        activeColor:
            symptom.isRedFlag ? AppTheme.emergencyRed : AppTheme.primaryTeal,
        checkColor: Colors.white,
        title: Text(
          symptom.name,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: symptom.isRedFlag
                ? AppTheme.emergencyRed
                : const Color(0xFF1E293B),
          ),
        ),
        subtitle: symptom.description.isNotEmpty
            ? Padding(
                padding: const EdgeInsets.only(top: 3.0),
                child: Text(
                  symptom.description,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              )
            : null,
        onChanged: (_) => _toggleSymptom(symptom.id),
      ),
    );
  }

  Widget _buildDurationSelector() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.schedule, size: 18, color: AppTheme.primaryTeal),
              SizedBox(width: 8),
              Text(
                'Há quanto tempo os sintomas começaram?',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildDurationChip(label: 'Hoje (< 24h)', days: 1),
              const SizedBox(width: 8),
              _buildDurationChip(label: '1 a 3 dias', days: 3),
              const SizedBox(width: 8),
              _buildDurationChip(label: '> 1 semana', days: 7),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDurationChip({required String label, required int days}) {
    final isSelected = _selectedDurationDays == days;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedDurationDays = days),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryTeal : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppTheme.primaryTeal : Colors.grey.shade300,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.white : Colors.grey.shade800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_selectedSymptomIds.length} selecionado(s)',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold),
                ),
                Text(
                  _selectedSymptomIds.isEmpty
                      ? 'Escolha ao menos 1'
                      : 'Pronto para avaliar',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _selectedSymptomIds.isEmpty ? null : _submitEvaluation,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Gerar Orientação'),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 60, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'Erro desconhecido',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadSymptoms,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar Novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
