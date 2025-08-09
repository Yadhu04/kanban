class Task {
  final String id;
  final String title;
  final String description;
  final String status; // "To Do" | "In Progress" | "Done"
  final String assignedTo;
  final String updatedBy;
  final DateTime updatedAt;
  final List<String> attachments; // URLs or local file paths
  final bool isSynced;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.assignedTo,
    required this.updatedBy,
    required this.updatedAt,
    this.attachments = const [],
    this.isSynced = true,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? status,
    String? assignedTo,
    String? updatedBy,
    DateTime? updatedAt,
    List<String>? attachments,
    bool? isSynced,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      assignedTo: assignedTo ?? this.assignedTo,
      updatedBy: updatedBy ?? this.updatedBy,
      updatedAt: updatedAt ?? this.updatedAt,
      attachments: attachments ?? this.attachments,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'status': status,
        'assignedTo': assignedTo,
        'updatedBy': updatedBy,
        'updatedAt': updatedAt.millisecondsSinceEpoch,
        'attachments': attachments,
        'isSynced': isSynced,
      };

  static Task fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      status: map['status'],
      assignedTo: map['assignedTo'],
      updatedBy: map['updatedBy'],
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt']),
      attachments: List<String>.from(map['attachments'] ?? []),
      isSynced: map['isSynced'] ?? true,
    );
  }
}
