import '../models/app_models.dart';
// import 'api_config.dart';

class ProjectService {
  static final List<Project> _mockProjects = [
    const Project(
      id: 'PRJ-001',
      name: 'Torre Reforma Norte',
      location: 'CDMX - Cuauhtémoc',
      status: 'En progreso',
    ),
    const Project(
      id: 'PRJ-002',
      name: 'Parque Industrial Vallejo',
      location: 'CDMX - Gustavo A. Madero',
      status: 'En progreso',
    ),
    const Project(
      id: 'PRJ-003',
      name: 'Residencial Alameda',
      location: 'CDMX - Centro',
      status: 'Planeación',
    ),
    const Project(
      id: 'PRJ-004',
      name: 'Puente Vehicular Sur',
      location: 'CDMX - Tlalpan',
      status: 'En progreso',
    ),
  ];

  static int _sequence = 5;

  Future<List<Project>> getProjects() async {
    await Future.delayed(const Duration(milliseconds: 200));
    // TODO: GET ${ApiConfig.documentsServiceUrl}/projects
    return List<Project>.from(_mockProjects);
  }

  Future<List<String>> getProjectNames() async {
    final projects = await getProjects();
    return projects.map((p) => p.name).toList();
  }

  Future<Project> createProject({
    required String name,
    required String location,
    required String status,
  }) async {
    await Future.delayed(const Duration(milliseconds: 250));
    // TODO: POST ${ApiConfig.documentsServiceUrl}/projects (requiere JWT de Admin)
    final project = Project(
      id: 'PRJ-${_sequence.toString().padLeft(3, '0')}',
      name: name.trim(),
      location: location.trim(),
      status: status,
    );
    _sequence++;
    _mockProjects.insert(0, project);
    return project;
  }

  Future<bool> updateProject(Project updated) async {
    await Future.delayed(const Duration(milliseconds: 250));
    // TODO: PUT ${ApiConfig.documentsServiceUrl}/projects/${updated.id}
    final index = _mockProjects.indexWhere((p) => p.id == updated.id);
    if (index == -1) return false;
    _mockProjects[index] = updated;
    return true;
  }

  Future<bool> deleteProject(String id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    // TODO: DELETE ${ApiConfig.documentsServiceUrl}/projects/$id
    final initialLength = _mockProjects.length;
    _mockProjects.removeWhere((p) => p.id == id);
    return _mockProjects.length < initialLength;
  }
}
