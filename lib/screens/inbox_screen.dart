import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/document_service.dart';
import 'document_viewer_screen.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final _documentService = DocumentService();
  List<ReportDocument> _documents = [];
  bool _isLoading = true;
  bool _sortByProject = false;

  @override
  void initState() {
    super.initState();
    _loadInbox();
  }

  Future<void> _loadInbox() async {
    setState(() => _isLoading = true);
    final docs = await _documentService.getInboxDocuments();
    if (!mounted) return;
    setState(() {
      _documents = docs;
      _applySorting();
      _isLoading = false;
    });
  }

  void _applySorting() {
    if (_sortByProject) {
      _documents.sort((a, b) {
        final projectCmp = a.project.compareTo(b.project);
        return projectCmp != 0 ? projectCmp : b.date.compareTo(a.date);
      });
    } else {
      _documents.sort((a, b) => b.date.compareTo(a.date));
    }
  }

  void _openViewer(ReportDocument doc) {
    // Sobrepone el visor de pantalla completa conservando la posición de lectura
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DocumentViewerScreen(document: doc),
      ),
    );
  }

  Future<void> _downloadDoc(ReportDocument doc) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Descargando ${doc.fileName}...')),
    );
    final ok = await _documentService.downloadDocument(doc);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${doc.fileName} descargado correctamente.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  String _formatDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    return '$day/$month/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bandeja de Entrada'),
        actions: [
          IconButton(
            tooltip: 'Actualizar buzón',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadInbox,
          ),
        ],
      ),
      body: Column(
        children: [
          // Selector de ordenamiento (Fecha / Proyecto)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: Colors.white,
            child: Row(
              children: [
                const Text(
                  'Ordenar por:',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(width: 10),
                ChoiceChip(
                  label: const Text('Fecha'),
                  selected: !_sortByProject,
                  onSelected: (_) {
                    setState(() {
                      _sortByProject = false;
                      _applySorting();
                    });
                  },
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Proyecto'),
                  selected: _sortByProject,
                  onSelected: (_) {
                    setState(() {
                      _sortByProject = true;
                      _applySorting();
                    });
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Lista de tarjetas de documentos recibidos
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: _documents.length,
                    itemBuilder: (context, index) {
                      final doc = _documents[index];
                      final isPdf = doc.fileType.toUpperCase() == 'PDF';

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _openViewer(doc),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primary
                                            .withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        doc.project,
                                        style: TextStyle(
                                          color: colorScheme.primary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      _formatDate(doc.date),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Icon(
                                      isPdf
                                          ? Icons.picture_as_pdf_rounded
                                          : Icons.image_rounded,
                                      color: isPdf ? Colors.red : Colors.blue,
                                      size: 32,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            doc.fileName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'De: ${doc.senderOrRecipient}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Visualizar documento',
                                      icon: Icon(
                                        Icons.visibility_rounded,
                                        color: colorScheme.primary,
                                      ),
                                      onPressed: () => _openViewer(doc),
                                    ),
                                    IconButton(
                                      tooltip: 'Descargar documento',
                                      icon: Icon(
                                        Icons.download_rounded,
                                        color: colorScheme.secondary,
                                      ),
                                      onPressed: () => _downloadDoc(doc),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  doc.comments,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
