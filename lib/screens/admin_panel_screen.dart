import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../services/auth_service.dart';
import '../services/directory_service.dart';
import '../services/project_service.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _projectService = ProjectService();
  final _directoryService = DirectoryService();

  List<Project> _projects = [];
  List<Employee> _employees = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final results = await Future.wait([
      _projectService.getProjects(),
      _directoryService.getEmployees(),
    ]);
    if (!mounted) return;
    setState(() {
      _projects = results[0] as List<Project>;
      _employees = results[1] as List<Employee>;
      _isLoading = false;
    });
  }

  void _showMessage(String text, {Color color = Colors.green}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: color),
    );
  }

  Future<void> _openProjectForm({Project? existing}) async {
    final result = await showDialog<Project>(
      context: context,
      builder: (_) => _ProjectFormDialog(existing: existing),
    );
    if (result == null) return;

    if (existing == null) {
      await _projectService.createProject(
        name: result.name,
        location: result.location,
        status: result.status,
      );
      _showMessage('Proyecto "${result.name}" creado.');
    } else {
      await _projectService.updateProject(result);
      _showMessage('Proyecto "${result.name}" actualizado.');
    }
    _loadData();
  }

  Future<void> _confirmDeleteProject(Project project) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar proyecto'),
        content: Text(
          '¿Seguro que deseas eliminar el proyecto "${project.name}" (${project.id})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await _projectService.deleteProject(project.id);
    _showMessage('Proyecto eliminado.', color: Colors.orange.shade800);
    _loadData();
  }

  Future<void> _openEmployeeForm({Employee? existing}) async {
    final result = await showDialog<Employee>(
      context: context,
      builder: (_) => _EmployeeFormDialog(existing: existing),
    );
    if (result == null) return;

    if (existing == null) {
      if (result.id.trim().toUpperCase() == AuthService.adminEmployeeId) {
        _showMessage(
          'Ese ID está reservado para el Administrador.',
          color: Colors.redAccent,
        );
        return;
      }
      final created = await _directoryService.createEmployee(result);
      if (!created) {
        _showMessage(
          'Ya existe un perfil con el ID ${result.id}.',
          color: Colors.redAccent,
        );
        return;
      }
      _showMessage('Perfil "${result.name}" creado.');
    } else {
      await _directoryService.updateEmployee(existing.id, result);
      _showMessage('Perfil "${result.name}" actualizado.');
    }
    _loadData();
  }

  Future<void> _confirmDeleteEmployee(Employee emp) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar perfil'),
        content: Text(
          '¿Seguro que deseas eliminar el perfil de "${emp.name}" (${emp.id})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await _directoryService.deleteEmployee(emp.id);
    _showMessage('Perfil eliminado.', color: Colors.orange.shade800);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = AuthService.currentSession?.isAdmin ?? false;
    final colorScheme = Theme.of(context).colorScheme;

    // Protección a nivel de pantalla: bloquea cualquier sesión no administradora
    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Acceso restringido')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_person_rounded, size: 64, color: Colors.red),
                const SizedBox(height: 12),
                const Text(
                  'Solo la sesión de Administrador puede gestionar proyectos y perfiles.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Volver al inicio'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isProjectsTab = _tabController.index == 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Administración'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: colorScheme.secondary,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.apartment_rounded), text: 'Proyectos'),
            Tab(icon: Icon(Icons.manage_accounts_rounded), text: 'Perfiles'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: colorScheme.secondary,
        foregroundColor: Colors.white,
        onPressed: () => isProjectsTab ? _openProjectForm() : _openEmployeeForm(),
        icon: const Icon(Icons.add_rounded),
        label: Text(isProjectsTab ? 'Nuevo Proyecto' : 'Nuevo Perfil'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildProjectsTab(colorScheme),
                _buildProfilesTab(colorScheme),
              ],
            ),
    );
  }

  Widget _buildProjectsTab(ColorScheme colorScheme) {
    if (_projects.isEmpty) {
      return const Center(
        child: Text('No hay proyectos registrados. Pulsa "Nuevo Proyecto".'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 88),
      itemCount: _projects.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final project = _projects[index];
        return Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
              child: Icon(Icons.apartment_rounded, color: colorScheme.primary),
            ),
            title: Text(
              project.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${project.id} • ${project.location}\nEstado: ${project.status}',
            ),
            isThreeLine: true,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Editar proyecto',
                  icon: Icon(Icons.edit_rounded, color: colorScheme.primary),
                  onPressed: () => _openProjectForm(existing: project),
                ),
                IconButton(
                  tooltip: 'Eliminar proyecto',
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                  onPressed: () => _confirmDeleteProject(project),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfilesTab(ColorScheme colorScheme) {
    if (_employees.isEmpty) {
      return const Center(
        child: Text('No hay perfiles registrados. Pulsa "Nuevo Perfil".'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 88),
      itemCount: _employees.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final emp = _employees[index];
        return Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: colorScheme.secondary.withValues(alpha: 0.15),
              child: Text(
                emp.name.isNotEmpty ? emp.name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              emp.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${emp.id} • ${emp.position}\n${emp.department} • ${emp.email}',
            ),
            isThreeLine: true,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Editar perfil',
                  icon: Icon(Icons.edit_rounded, color: colorScheme.primary),
                  onPressed: () => _openEmployeeForm(existing: emp),
                ),
                IconButton(
                  tooltip: 'Eliminar perfil',
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                  onPressed: () => _confirmDeleteEmployee(emp),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProjectFormDialog extends StatefulWidget {
  final Project? existing;
  const _ProjectFormDialog({this.existing});

  @override
  State<_ProjectFormDialog> createState() => _ProjectFormDialogState();
}

class _ProjectFormDialogState extends State<_ProjectFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late String _status;

  static const _statuses = [
    'En progreso',
    'Planeación',
    'Pausado',
    'Finalizado',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _locationController =
        TextEditingController(text: widget.existing?.location ?? '');
    _status = widget.existing?.status ?? _statuses.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final project = Project(
      id: widget.existing?.id ?? '',
      name: _nameController.text.trim(),
      location: _locationController.text.trim(),
      status: _status,
    );
    Navigator.pop(context, project);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      title: Text(isEdit ? 'Modificar Proyecto' : 'Nuevo Proyecto'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre del proyecto'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Ingresa el nombre' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Ubicación'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Ingresa la ubicación' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Estado'),
                items: _statuses
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _status = v);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(isEdit ? 'Guardar cambios' : 'Crear'),
        ),
      ],
    );
  }
}

class _EmployeeFormDialog extends StatefulWidget {
  final Employee? existing;
  const _EmployeeFormDialog({this.existing});

  @override
  State<_EmployeeFormDialog> createState() => _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends State<_EmployeeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _idController;
  late final TextEditingController _nameController;
  late final TextEditingController _positionController;
  late final TextEditingController _departmentController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController(text: widget.existing?.id ?? '');
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _positionController =
        TextEditingController(text: widget.existing?.position ?? '');
    _departmentController =
        TextEditingController(text: widget.existing?.department ?? '');
    _emailController =
        TextEditingController(text: widget.existing?.email ?? '');
    _passwordController =
        TextEditingController(text: widget.existing?.password ?? '');
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _positionController.dispose();
    _departmentController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final pass = _passwordController.text.trim();
    final employee = Employee(
      id: _idController.text.trim().toUpperCase(),
      name: _nameController.text.trim(),
      position: _positionController.text.trim(),
      department: _departmentController.text.trim(),
      email: _emailController.text.trim(),
      password: pass.isEmpty ? null : pass,
    );
    Navigator.pop(context, employee);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return AlertDialog(
      title: Text(isEdit ? 'Modificar Perfil' : 'Nuevo Perfil'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _idController,
                enabled: !isEdit,
                decoration: const InputDecoration(
                  labelText: 'ID de Empleado',
                  hintText: 'Ej. EMP-1200',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Ingresa el ID' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombre completo'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Ingresa el nombre' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _positionController,
                decoration: const InputDecoration(labelText: 'Puesto'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Ingresa el puesto' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _departmentController,
                decoration: const InputDecoration(labelText: 'Departamento / Obra'),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Ingresa el departamento'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Correo corporativo'),
                validator: (v) => v == null || !v.contains('@')
                    ? 'Ingresa un correo válido'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña asignada (opcional)',
                  hintText: 'Dejar vacío para acceso estándar',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(isEdit ? 'Guardar cambios' : 'Crear'),
        ),
      ],
    );
  }
}
