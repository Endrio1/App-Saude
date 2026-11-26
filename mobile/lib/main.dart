import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'screens/catalog_screen.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/symptoms_selection_screen.dart';
import 'screens/units_list_screen.dart';
import 'services/local_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Bloquear orientação retrato para melhor leitura clínica e consistência
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Inicializa o serviço de armazenamento seguro local
  await LocalStorageService.getInstance();

  runApp(const SaudeOrientacaoApp());
}

class SaudeOrientacaoApp extends StatelessWidget {
  const SaudeOrientacaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Saúde',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainWrapperScreen(),
    );
  }
}

/// Estrutura principal: menu inferior único com as 5 áreas do app.
class MainWrapperScreen extends StatefulWidget {
  const MainWrapperScreen({super.key});

  @override
  State<MainWrapperScreen> createState() => _MainWrapperScreenState();
}

class _MainWrapperScreenState extends State<MainWrapperScreen> {
  int _index = AppTabs.home;

  // As abas só são construídas na primeira visita, para não disparar várias
  // chamadas à API e pedidos de localização logo na abertura do app.
  final Set<int> _visited = {AppTabs.home};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkInitialDisclaimer();
    });
  }

  void _goTo(int index) {
    setState(() {
      _index = index;
      _visited.add(index);
    });
  }

  Widget _buildPage(int index) {
    if (!_visited.contains(index)) return const SizedBox.shrink();

    switch (index) {
      case AppTabs.home:
        return HomeScreen(isActive: _index == AppTabs.home, onNavigate: _goTo);
      case AppTabs.symptoms:
        return const SymptomsSelectionScreen();
      case AppTabs.units:
        return const UnitsListScreen();
      case AppTabs.catalog:
        return const CatalogScreen();
      default:
        return const SettingsScreen();
    }
  }

  Future<void> _checkInitialDisclaimer() async {
    final storage = await LocalStorageService.getInstance();
    final hasAccepted = storage.hasAcceptedDisclaimer();

    if (!hasAccepted && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Column(
            children: [
              Image.asset('assets/images/logo.png', height: 72),
              const SizedBox(height: AppTheme.s12),
              const Text(
                'Aviso Importante',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Bem-vindo ao aplicativo informativo de Orientação em Saúde.',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 10),
                Text(
                  '• Este aplicativo é estritamente orientativo para ajudar você a identificar se deve procurar uma Unidade Básica de Saúde (UBS) ou uma UPA 24h.\n\n'
                  '• Ele NÃO realiza diagnósticos médicos, NÃO substitui consulta médica e NÃO realiza agendamentos ou encaminhamentos.\n\n'
                  '• Nenhum dado pessoal ou histórico médico é gravado em servidores. Sua privacidade é integral.\n\n'
                  '• Em emergências graves (dor forte no peito, falta de ar severa ou desmaio), ligue 192 (SAMU) imediatamente.',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade800, height: 1.4),
                ),
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await storage.setDisclaimerAccepted(true);
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('Entendi e Aceito'),
              ),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Voltar em qualquer aba leva ao Início; só sai do app a partir do Início.
      canPop: _index == AppTabs.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(AppTabs.home);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: List.generate(5, _buildPage),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _goTo,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Início',
            ),
            NavigationDestination(
              icon: Icon(Icons.fact_check_outlined),
              selectedIcon: Icon(Icons.fact_check),
              label: 'Sintomas',
            ),
            NavigationDestination(
              icon: Icon(Icons.local_hospital_outlined),
              selectedIcon: Icon(Icons.local_hospital),
              label: 'Unidades',
            ),
            NavigationDestination(
              icon: Icon(Icons.vaccines_outlined),
              selectedIcon: Icon(Icons.vaccines),
              label: 'Vacinas',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Ajustes',
            ),
          ],
        ),
      ),
    );
  }
}
