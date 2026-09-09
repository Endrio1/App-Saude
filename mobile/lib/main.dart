import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'screens/home_screen.dart';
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

class MainWrapperScreen extends StatefulWidget {
  const MainWrapperScreen({super.key});

  @override
  State<MainWrapperScreen> createState() => _MainWrapperScreenState();
}

class _MainWrapperScreenState extends State<MainWrapperScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkInitialDisclaimer();
    });
  }

  Future<void> _checkInitialDisclaimer() async {
    final storage = await LocalStorageService.getInstance();
    final hasAccepted = storage.hasAcceptedDisclaimer();

    if (!hasAccepted && mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.shield_outlined, color: AppTheme.primaryTeal, size: 28),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Aviso Importante',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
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
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade800, height: 1.35),
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                await storage.setDisclaimerAccepted(true);
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Entendi e Aceito'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const HomeScreen();
  }
}
