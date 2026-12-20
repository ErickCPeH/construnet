import '../models/app_models.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'api_config.dart';

class AuthService {
  static UserSession? currentSession;

  Future<UserSession?> login({
    required String employeeId,
    required String password,
  }) async {
    // Simulación de latencia de red
    await Future.delayed(const Duration(milliseconds: 700));

    // TODO: Conectar con el microservicio de autenticación:
    // final response = await http.post(
    //   Uri.parse('${ApiConfig.authServiceUrl}/login'),
    //   headers: ApiConfig.defaultHeaders(),
    //   body: jsonEncode({'employeeId': employeeId, 'password': password}),
    // );
    // if (response.statusCode == 200) {
    //   currentSession = UserSession.fromJson(jsonDecode(response.body));
    //   return currentSession;
    // }
    // return null;

    if (employeeId.trim().isNotEmpty && password.trim().isNotEmpty) {
      currentSession = UserSession(
        employeeId: employeeId.trim(),
        fullName: 'Ing. Residente ($employeeId)',
        role: 'Supervisor de Obra',
        token: 'mock-jwt-token-construnet',
      );
      return currentSession;
    }
    return null;
  }

  Future<void> logout() async {
    // TODO: Invocar endpoint de cierre de sesión / revocación de token
    currentSession = null;
  }
}
