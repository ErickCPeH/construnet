import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/auth_service.dart';
import '../services/document_service.dart';
import 'directory_screen.dart';
import 'inbox_screen.dart';
import 'login_screen.dart';
import 'send_report_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _documentService = DocumentService();
  final _authService = AuthService();

  List<ReportDocument> _sentHistory = [];
  bool _isLoadingHistory = true;

  @override
  void initState() {
    super.initState();
    _loadSentHistory();
  }

  Future<void> _loadSentHistory() async {
    setState(() => _isLoadingHistory = true);
    final history = await _documentService.getSentHistory();
    if (!mounted) return;
    setState(() {
      _sentHistory = history;
      _isLoadingHistory = false;
    });
  }

  Future<void> _openNewReport() async {
    // Navegación Push; al volver con Pop(true), recarga el historial
    final sentSuccessfully = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const SendReportScreen()),
    );

    if (sentSuccessfully == true) {
      _loadSentHistory();
    }
  }

  void _openInbox() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const InboxScreen()),
    );
  }

  void _openDirectory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DirectoryScreen()),
    );
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  String _formatDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/${dt.year} $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final session = AuthService.currentSession;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ConstruNet - Inicio'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout_rounded),
            onPressed: _logout,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bienvenida de sesión
            Text(
              'Bienvenido, ${session?.fullName ?? "Colaborador"}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            Text(
              'ID: ${session?.employeeId ?? "---"} • ${session?.role ?? ""}',
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 18),

            // Botones grandes de acceso rápido
            _DashboardActionButton(
              icon: Icons.upload_file_rounded,
              title: 'Nuevo Reporte / Envío',
              subtitle: 'Enviar planos, avances o reportes fotográficos',
              color: colorScheme.secondary,
              onTap: _openNewReport,
            ),
            const SizedBox(height: 12),
            _DashboardActionButton(
              icon: Icons.inbox_rounded,
              title: 'Bandeja de Entrada',
              subtitle: 'Consultar y descargar documentos recibidos',
              color: colorScheme.primary,
              onTap: _openInbox,
            ),
            const SizedBox(height: 12),
            _DashboardActionButton(
              icon: Icons.contacts_rounded,
              title: 'Directorio de Empleados',
              subtitle: 'Contactos de obra y oficinas centrales',
              color: const Color(0xFF2E6B62),
              onTap: _openDirectory,
            ),

            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Historial reciente de envíos',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                IconButton(
                  tooltip: 'Actualizar historial',
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  onPressed: _loadSentHistory,
                ),
              ],
            ),
            const SizedBox(height: 4),

            // ListView con el historial reciente
            Expanded(
              child: _isLoadingHistory
                  ? const Center(child: CircularProgressIndicator())
                  : _sentHistory.isEmpty
                      ? const Center(
                          child: Text(
                            'Aún no hay archivos enviados recientemente.',
                            style: TextStyle(color: Colors.black54),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _sentHistory.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final item = _sentHistory[index];
                            final isPdf = item.fileType.toUpperCase() == 'PDF';

                            return Card(
                              elevation: 1,
                              margin: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isPdf
                                      ? Colors.red.shade50
                                      : Colors.blue.shade50,
                                  child: Icon(
                                    isPdf
                                        ? Icons.picture_as_pdf_rounded
                                        : Icons.image_rounded,
                                    color: isPdf ? Colors.red : Colors.blue,
                                  ),
                                ),
                                title: Text(
                                  item.fileName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  '${item.project}\nPara: ${item.senderOrRecipient}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: Text(
                                  _formatDate(item.date),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                                isThreeLine: true,
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardActionButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _DashboardActionButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(12),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
