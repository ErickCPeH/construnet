import '../models/app_models.dart';
// import 'api_config.dart';

class DocumentService {
  // Almacenamiento temporal en memoria para pruebas sin backend
  static final List<ReportDocument> _mockSentHistory = [
    ReportDocument(
      id: 'ENV-001',
      fileName: 'Reporte_Cimentacion_Sem12.pdf',
      fileType: 'PDF',
      project: 'Torre Reforma Norte',
      senderOrRecipient: 'Oficina Central - Dirección Técnica',
      comments: 'Avance del 85% en colado de zapatas sector B.',
      date: DateTime.now().subtract(const Duration(hours: 3)),
      fileSize: '4.2 MB',
    ),
    ReportDocument(
      id: 'ENV-002',
      fileName: 'Evidencia_Acero_Lote4.jpg',
      fileType: 'JPG',
      project: 'Parque Industrial Vallejo',
      senderOrRecipient: 'Control de Calidad',
      comments: 'Fotografía de recepción de varilla corrugada.',
      date: DateTime.now().subtract(const Duration(days: 1)),
      fileSize: '2.8 MB',
    ),
  ];

  static final List<ReportDocument> _mockInbox = [
    ReportDocument(
      id: 'REC-101',
      fileName: 'Plano_Estructural_Rev04.pdf',
      fileType: 'PDF',
      project: 'Torre Reforma Norte',
      senderOrRecipient: 'Arq. Sofía Mendoza (Oficina Central)',
      comments: 'Actualización aprobada de ejes estructurales nivel 3.',
      date: DateTime.now().subtract(const Duration(hours: 2)),
      fileSize: '12.5 MB',
    ),
    ReportDocument(
      id: 'REC-102',
      fileName: 'Autorizacion_Materiales_Q4.pdf',
      fileType: 'PDF',
      project: 'Residencial Alameda',
      senderOrRecipient: 'Compras y Suministros',
      comments: 'Orden de compra liberada para concreto premezclado.',
      date: DateTime.now().subtract(const Duration(days: 1, hours: 5)),
      fileSize: '1.1 MB',
    ),
    ReportDocument(
      id: 'REC-103',
      fileName: 'Inspeccion_Seguridad_Obra.jpg',
      fileType: 'JPG',
      project: 'Parque Industrial Vallejo',
      senderOrRecipient: 'Seguridad e Higiene',
      comments: 'Observaciones de señalización en zona de grúa.',
      date: DateTime.now().subtract(const Duration(days: 2)),
      fileSize: '3.4 MB',
    ),
  ];

  Future<List<String>> getProjects() async {
    // TODO: GET ${ApiConfig.documentsServiceUrl}/projects
    return const [
      'Torre Reforma Norte',
      'Parque Industrial Vallejo',
      'Residencial Alameda',
      'Puente Vehicular Sur',
    ];
  }

  Future<List<ReportDocument>> getSentHistory() async {
    await Future.delayed(const Duration(milliseconds: 300));
    // TODO: GET ${ApiConfig.documentsServiceUrl}/reports/sent
    return List<ReportDocument>.from(_mockSentHistory);
  }

  Future<List<ReportDocument>> getInboxDocuments() async {
    await Future.delayed(const Duration(milliseconds: 350));
    // TODO: GET ${ApiConfig.documentsServiceUrl}/reports/inbox
    return List<ReportDocument>.from(_mockInbox);
  }

  Future<bool> sendReport({
    required String project,
    required String recipient,
    required String comments,
    required String fileName,
    required String fileType,
    String? localFilePath,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    // TODO: Implementar MultipartRequest hacia:
    // POST ${ApiConfig.documentsServiceUrl}/reports/upload
    // Adjuntando localFilePath junto con los metadatos del reporte.

    final newDoc = ReportDocument(
      id: 'ENV-00${_mockSentHistory.length + 1}',
      fileName: fileName,
      fileType: fileType,
      project: project,
      senderOrRecipient: recipient,
      comments: comments,
      date: DateTime.now(),
      fileSize: fileType == 'PDF' ? '5.1 MB' : '2.3 MB',
    );

    _mockSentHistory.insert(0, newDoc);
    return true;
  }

  Future<bool> downloadDocument(ReportDocument document) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // TODO: GET ${ApiConfig.documentsServiceUrl}/reports/${document.id}/download
    return true;
  }
}
