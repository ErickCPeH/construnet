class UserSession {
  final String employeeId;
  final String fullName;
  final String role;
  final String token;

  const UserSession({
    required this.employeeId,
    required this.fullName,
    required this.role,
    required this.token,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      employeeId: json['employeeId'] ?? '',
      fullName: json['fullName'] ?? '',
      role: json['role'] ?? '',
      token: json['token'] ?? '',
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

  const Employee({
    required this.id,
    required this.name,
    required this.position,
    required this.department,
    required this.email,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      position: json['position'] ?? '',
      department: json['department'] ?? '',
      email: json['email'] ?? '',
    );
  }
}
