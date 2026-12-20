class ApiConfig {
  // Reemplazar con las URLs reales (API Gateway o microservicios individuales)
  static const String authServiceUrl = 'https://api.construnet.local/ms-auth/v1';
  static const String documentsServiceUrl = 'https://api.construnet.local/ms-documents/v1';
  static const String directoryServiceUrl = 'https://api.construnet.local/ms-directory/v1';

  // Headers base para futuras peticiones HTTP (agregar Bearer Token tras login)
  static Map<String, String> defaultHeaders({String? token}) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };
}
