import 'package:hive/hive.dart';
import '../../domain/entities/task.dart';
part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  String id;
  @HiveField(1)
  String title;
  @HiveField(2)
  String description;
  @HiveField(3)
  String status;
  @HiveField(4)
  String assignedTo;
  @HiveField(5)
  String updatedBy;
  @HiveField(6)
  DateTime updatedAt;
  @HiveField(7)
  List<String> attachments;
  @HiveField(8)
  bool isSynced;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.assignedTo,
    required this.updatedBy,
    required this.updatedAt,
    required this.attachments,
    required this.isSynced,
  });

  factory TaskModel.fromEntity(Task task) => TaskModel(
        id: task.id,
        title: task.title,
        description: task.description,
        status: task.status,
        assignedTo: task.assignedTo,
        updatedBy: task.updatedBy,
        updatedAt: task.updatedAt,
        attachments: task.attachments,
        isSynced: task.isSynced,
      );

  Task toEntity() => Task(
        id: id,
        title: title,
        description: description,
        status: status,
        assignedTo: assignedTo,
        updatedBy: updatedBy,
        updatedAt: updatedAt,
        attachments: attachments,
        isSynced: isSynced,
      );
}
