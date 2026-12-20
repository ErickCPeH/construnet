import '../models/app_models.dart';
import 'directory_service.dart';
// import 'api_config.dart';

class AuthService {
  static UserSession? currentSession;

  // Credenciales de la sesión única de Administrador (solo para fase sin backend).
  // TODO: Al conectar ms-auth, mover la validación de contraseña y roles (RBAC)
  // exclusivamente al servidor y eliminar credenciales locales del cliente.
  static const String adminEmployeeId = 'ADMIN-001';
  static const String _adminPassword = 'ConstruNet#2026';

  Future<UserSession?> login({
    required String employeeId,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final cleanId = employeeId.trim();
    final cleanPassword = password.trim();
    if (cleanId.isEmpty || cleanPassword.isEmpty) return null;

    // 1. Sesión única de Administrador con contraseña específica obligatoria
    if (cleanId.toUpperCase() == adminEmployeeId) {
      if (cleanPassword == _adminPassword) {
        currentSession = const UserSession(
          employeeId: adminEmployeeId,
          fullName: 'Administrador General',
          role: 'Administrador del Sistema',
          token: 'mock-admin-jwt-construnet',
          isAdmin: true,
        );
        return currentSession;
      }
      // Contraseña incorrecta para la cuenta de administrador
      return null;
    }

    // 2. Usuario estándar existente en el Directorio de Perfiles
    final existingProfile = DirectoryService.findByIdSync(cleanId);
    if (existingProfile != null) {
      if (existingProfile.password != null &&
          existingProfile.password!.isNotEmpty &&
          existingProfile.password != cleanPassword) {
        return null;
      }
      currentSession = UserSession(
        employeeId: existingProfile.id,
        fullName: existingProfile.name,
        role: existingProfile.position,
        token: 'mock-jwt-token-${existingProfile.id}',
        isAdmin: false,
      );
      return currentSession;
    }

    // 3. Acceso de prueba para cualquier otro ID estándar
    currentSession = UserSession(
      employeeId: cleanId,
      fullName: 'Ing. Residente ($cleanId)',
      role: 'Supervisor de Obra',
      token: 'mock-jwt-token-construnet',
      isAdmin: false,
    );
    return currentSession;
  }

  Future<void> logout() async {
    // TODO: Invocar endpoint de revocación de sesión en ms-auth
    currentSession = null;
  }
}
