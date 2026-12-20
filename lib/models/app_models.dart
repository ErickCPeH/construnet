class UserSession {
  final String employeeId;
  final String fullName;
  final String role;
  final String token;
  final bool isAdmin;

  const UserSession({
    required this.employeeId,
    required this.fullName,
    required this.role,
    required this.token,
    this.isAdmin = false,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      employeeId: json['employeeId'] ?? '',
      fullName: json['fullName'] ?? '',
      role: json['role'] ?? '',
      token: json['token'] ?? '',
      isAdmin: json['isAdmin'] == true,
    );
  }
}

class Project {
  final String id;
  final String name;
  final String location;
  final String status; // 'En progreso', 'Planeación', 'Pausado', 'Finalizado'

  const Project({
    required this.id,
    required this.name,
    required this.location,
    required this.status,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      location: json['location'] ?? '',
      status: json['status'] ?? 'En progreso',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'location': location,
        'status': status,
      };

  Project copyWith({
    String? id,
    String? name,
    String? location,
    String? status,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      status: status ?? this.status,
    );
  }
}

class ReportDocument {
  final String id;
  final String fileName;
  final String fileType; // 'PDF', 'JPG', 'PNG', 'XLSX'
  final String project;
  final String senderOrRecipient;
  final String comments;
  final DateTime date;
  final String fileSize;
  final String? fileUrl;

  const ReportDocument({
    required this.id,
    required this.fileName,
    required this.fileType,
    required this.project,
    required this.senderOrRecipient,
    required this.comments,
    required this.date,
    required this.fileSize,
    this.fileUrl,
  });

  factory ReportDocument.fromJson(Map<String, dynamic> json) {
    return ReportDocument(
      id: json['id'] ?? '',
      fileName: json['fileName'] ?? '',
      fileType: json['fileType'] ?? 'PDF',
      project: json['project'] ?? '',
      senderOrRecipient: json['senderOrRecipient'] ?? '',
      comments: json['comments'] ?? '',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      fileSize: json['fileSize'] ?? '0 KB',
      fileUrl: json['fileUrl'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fileName': fileName,
        'fileType': fileType,
        'project': project,
        'senderOrRecipient': senderOrRecipient,
        'comments': comments,
        'date': date.toIso8601String(),
        'fileSize': fileSize,
        'fileUrl': fileUrl,
      };
}

class Employee {
  final String id;
  final String name;
  final String position;
  final String department;
  final String email;
  final String? password;

  const Employee({
    required this.id,
    required this.name,
    required this.position,
    required this.department,
    required this.email,
    this.password,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      position: json['position'] ?? '',
      department: json['department'] ?? '',
      email: json['email'] ?? '',
      password: json['password'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'position': position,
        'department': department,
        'email': email,
      };

  Employee copyWith({
    String? id,
    String? name,
    String? position,
    String? department,
    String? email,
    String? password,
  }) {
    return Employee(
      id: id ?? this.id,
      name: name ?? this.name,
      position: position ?? this.position,
      department: department ?? this.department,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }
}
