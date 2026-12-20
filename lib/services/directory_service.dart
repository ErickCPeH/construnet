import '../models/app_models.dart';
// import 'api_config.dart';

class DirectoryService {
  static final List<Employee> _mockEmployees = [
    const Employee(
      id: 'EMP-1024',
      name: 'Arq. Sofía Mendoza',
      position: 'Coordinadora de Proyectos',
      department: 'Oficina Central',
      email: 'smendoza@construnet.com',
    ),
    const Employee(
      id: 'EMP-1089',
      name: 'Ing. Roberto Castillo',
      position: 'Residente de Obra',
      department: 'Torre Reforma Norte',
      email: 'rcastillo@construnet.com',
    ),
    const Employee(
      id: 'EMP-1102',
      name: 'Lic. Mariana Vega',
      position: 'Jefa de Compras',
      department: 'Suministros',
      email: 'mvega@construnet.com',
    ),
    const Employee(
      id: 'EMP-1155',
      name: 'Ing. Carlos Ramírez',
      position: 'Supervisor de Seguridad',
      department: 'Seguridad e Higiene',
      email: 'cramirez@construnet.com',
    ),
  ];

  static Employee? findByIdSync(String employeeId) {
    final normalized = employeeId.trim().toUpperCase();
    for (final emp in _mockEmployees) {
      if (emp.id.toUpperCase() == normalized) return emp;
    }
    return null;
  }

  Future<List<Employee>> getEmployees() async {
    await Future.delayed(const Duration(milliseconds: 250));
    // TODO: GET ${ApiConfig.directoryServiceUrl}/employees
    return List<Employee>.from(_mockEmployees);
  }

  Future<bool> createEmployee(Employee employee) async {
    await Future.delayed(const Duration(milliseconds: 250));
    // TODO: POST ${ApiConfig.directoryServiceUrl}/employees (requiere JWT de Admin)
    final exists = _mockEmployees.any(
      (e) => e.id.toUpperCase() == employee.id.trim().toUpperCase(),
    );
    if (exists) return false;
    _mockEmployees.insert(0, employee);
    return true;
  }

  Future<bool> updateEmployee(String originalId, Employee updated) async {
    await Future.delayed(const Duration(milliseconds: 250));
    // TODO: PUT ${ApiConfig.directoryServiceUrl}/employees/$originalId
    final index = _mockEmployees.indexWhere((e) => e.id == originalId);
    if (index == -1) return false;
    _mockEmployees[index] = updated;
    return true;
  }

  Future<bool> deleteEmployee(String id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    // TODO: DELETE ${ApiConfig.directoryServiceUrl}/employees/$id
    final initialLength = _mockEmployees.length;
    _mockEmployees.removeWhere((e) => e.id == id);
    return _mockEmployees.length < initialLength;
  }
}
