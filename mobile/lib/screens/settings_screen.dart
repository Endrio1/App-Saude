import 'package:flutter/material.dart';
import '../core/constants/api_constants.dart';
import '../core/theme/app_theme.dart';
import '../services/local_storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _apiUrlController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final storage = await LocalStorageService.getInstance();
    setState(() {
      _nameController.text = storage.getUserName() ?? '';
      _apiUrlController.text = storage.getCustomApiUrl() ?? '';
      _isLoading = false;
    });
  }

  Future<void> _saveName() async {
    final storage = await LocalStorageService.getInstance();
    await storage.setUserName(_nameController.text);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nome salvo com sucesso localmente neste aparelho.'),
          backgroundColor: AppTheme.basicCareGreen,
        ),
      );
    }
  }

  Future<void> _saveApiUrl() async {
    final storage = await LocalStorageService.getInstance();
    await storage.setCustomApiUrl(_apiUrlController.text);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('URL do servidor atualizada.'),
          backgroundColor: AppTheme.primaryTeal,
        ),
      );
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Limpar Dados Locais?'),
        content: const Text(
          'Isso apagará o nome de personalização e as preferências salvas exclusivamente neste aparelho celular.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.emergencyRed),
            child: const Text('Sim, Limpar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final storage = await LocalStorageService.getInstance();
      await storage.clearAllLocalData();
      setState(() {
        _nameController.clear();
        _apiUrlController.clear();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dados locais apagados com sucesso.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacidade e Configurações'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryTeal))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cartão de Personalização (Nome Local)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.badge_outlined, color: AppTheme.primaryTeal),
                          SizedBox(width: 8),
                          Text(
                            'Personalização de Saudação',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Seu nome será usado apenas na saudação inicial da tela inicial. Ele fica armazenado somente na memória deste aparelho e nunca é enviado para nenhum banco de dados.',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.3),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Como você gostaria de ser chamado?',
                          hintText: 'Ex: Maria, João',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          onPressed: _saveName,
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text('Salvar no Aparelho'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Cartão de Compromisso de Privacidade
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4), // Verde suave
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.shield_outlined, color: AppTheme.basicCareGreen),
                          SizedBox(width: 8),
                          Text(
                            'Termos de Privacidade & Segurança',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.basicCareGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildPrivacyBullet(
                        'Sem Cadastro ou Login: O aplicativo é de acesso universal e aberto.',
                      ),
                      _buildPrivacyBullet(
                        'Sem Histórico Médico: Nenhum sintoma selecionado é associado à sua pessoa ou salvo no servidor.',
                      ),
                      _buildPrivacyBullet(
                        'Sem Agendamento ou Prontuário: O app não intermedia filas, consultas ou encaminhamentos com o SUS.',
                      ),
                      _buildPrivacyBullet(
                        'Caráter Orientativo: Toda recomendação é puramente educativa, baseada nas diretrizes públicas do Ministério da Saúde.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Configuração Avançada de Conexão (Para Desenvolvedor/Ambiente Local)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.settings_ethernet, color: AppTheme.secondaryBlue),
                          SizedBox(width: 8),
                          Text(
                            'Endereço do Servidor (API)',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Padrão Android Emulator: http://10.0.2.2:3000/api\nEm caso de teste com celular físico no Wi-Fi, use o IP do seu computador (ex: http://192.168.1.50:3000/api).',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _apiUrlController,
                        decoration: InputDecoration(
                          labelText: 'URL da API Backend',
                          hintText: ApiConstants.defaultBaseUrl,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () {
                              _apiUrlController.clear();
                              _saveApiUrl();
                            },
                            child: const Text('Restaurar Padrão'),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _saveApiUrl,
                            child: const Text('Salvar'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Limpeza de Dados
                OutlinedButton.icon(
                  onPressed: _clearAllData,
                  icon: const Icon(Icons.delete_outline, color: AppTheme.emergencyRed),
                  label: const Text(
                    'Limpar Todos os Dados Locais',
                    style: TextStyle(color: AppTheme.emergencyRed),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.emergencyRed),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
    );
  }

  Widget _buildPrivacyBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check, size: 16, color: AppTheme.basicCareGreen),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade800, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}
