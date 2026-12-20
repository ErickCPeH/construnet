import '../models/app_models.dart';
// import 'api_config.dart';

class DirectoryService {
  Future<List<Employee>> getEmployees() async {
    await Future.delayed(const Duration(milliseconds: 350));

    // TODO: GET ${ApiConfig.directoryServiceUrl}/employees
    return const [
      Employee(
        id: 'EMP-1024',
        name: 'Arq. Sofía Mendoza',
        position: 'Coordinadora de Proyectos',
        department: 'Oficina Central',
        email: 'smendoza@construnet.com',
      ),
      Employee(
        id: 'EMP-1089',
        name: 'Ing. Roberto Castillo',
        position: 'Residente de Obra',
        department: 'Torre Reforma Norte',
        email: 'rcastillo@construnet.com',
      ),
      Employee(
        id: 'EMP-1102',
        name: 'Lic. Mariana Vega',
        position: 'Jefa de Compras',
        department: 'Suministros',
        email: 'mvega@construnet.com',
      ),
      Employee(
        id: 'EMP-1155',
        name: 'Ing. Carlos Ramírez',
        position: 'Supervisor de Seguridad',
        department: 'Seguridad e Higiene',
        email: 'cramirez@construnet.com',
      ),
    ];
  }
}
