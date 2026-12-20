import 'package:flutter/material.dart';
import '../services/document_service.dart';

class SendReportScreen extends StatefulWidget {
  const SendReportScreen({super.key});

  @override
  State<SendReportScreen> createState() => _SendReportScreenState();
}

class _SendReportScreenState extends State<SendReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _recipientController = TextEditingController();
  final _commentsController = TextEditingController();
  final _documentService = DocumentService();

  List<String> _projects = [];
  String? _selectedProject;
  String? _attachedFileName;
  String? _attachedFileType;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final projects = await _documentService.getProjects();
    if (!mounted) return;
    setState(() => _projects = projects);
  }

  @override
  void dispose() {
    _recipientController.dispose();
    _commentsController.dispose();
    super.dispose();
  }

  // Selector simulado listo para conectar file_picker / image_picker
  Future<void> _pickAttachment() async {
    // TODO: Integrar paquete file_picker (para PDF) o image_picker (para cámara/galería)
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Seleccionar tipo de adjunto (Simulación)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
              title: const Text('Adjuntar Plano / Documento PDF'),
              subtitle: const Text('Plano_Avance_Obra.pdf'),
              onTap: () => Navigator.pop(context, {
                'name': 'Plano_Avance_Obra.pdf',
                'type': 'PDF',
              }),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: Colors.blue),
              title: const Text('Adjuntar Fotografía de Obra'),
              subtitle: const Text('Foto_Reporte_Diario.jpg'),
              onTap: () => Navigator.pop(context, {
                'name': 'Foto_Reporte_Diario.jpg',
                'type': 'JPG',
              }),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _attachedFileName = result['name'];
        _attachedFileType = result['type'];
      });
    }
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    if (_attachedFileName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes adjuntar un archivo o fotografía antes de enviar.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSending = true);

    final ok = await _documentService.sendReport(
      project: _selectedProject!,
      recipient: _recipientController.text.trim(),
      comments: _commentsController.text.trim(),
      fileName: _attachedFileName!,
      fileType: _attachedFileType ?? 'PDF',
    );

    if (!mounted) return;
    setState(() => _isSending = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reporte enviado exitosamente.'),
          backgroundColor: Colors.green,
        ),
      );
      // Cierra la pantalla (Pop) y devuelve true al Dashboard para refrescar el historial
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Reporte / Envío'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Menú desplegable para seleccionar Proyecto
              DropdownButtonFormField<String>(
                initialValue: _selectedProject,
                decoration: const InputDecoration(
                  labelText: 'Proyecto',
                  prefixIcon: Icon(Icons.apartment_rounded),
                ),
                items: _projects
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (value) => setState(() => _selectedProject = value),
                validator: (value) =>
                    value == null ? 'Selecciona un proyecto' : null,
              ),
              const SizedBox(height: 16),

              // Campo Destinatario
              TextFormField(
                controller: _recipientController,
                decoration: const InputDecoration(
                  labelText: 'Destinatario',
                  hintText: 'Ej. Oficina Central o nombre del encargado',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Indica el destinatario';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Campo Comentarios del informe
              TextFormField(
                controller: _commentsController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Comentarios del informe',
                  hintText: 'Describe avances, incidencias o notas del archivo...',
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Agrega comentarios sobre el envío';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Botón destacado para Adjuntar Archivo/Fotografía
              OutlinedButton.icon(
                onPressed: _isSending ? null : _pickAttachment,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: colorScheme.secondary, width: 1.8),
                  foregroundColor: colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: Icon(Icons.attach_file_rounded, color: colorScheme.secondary),
                label: Text(
                  _attachedFileName == null
                      ? 'Adjuntar Archivo / Fotografía'
                      : 'Cambiar adjunto: $_attachedFileName',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),

              if (_attachedFileName != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Archivo listo: $_attachedFileName ($_attachedFileType)',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 28),

              // Botón Enviar
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isSending ? null : _submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: _isSending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(
                    _isSending ? 'Enviando...' : 'Enviar',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
