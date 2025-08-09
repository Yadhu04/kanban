import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/task.dart';

class TasksRemoteDataSource {
  final FirebaseFirestore firestore;
  TasksRemoteDataSource({required this.firestore});

  CollectionReference<Map<String, dynamic>> get collection =>
      firestore.collection('tasks');

  Future<List<Task>> fetchTasks() async {
    final snapshot = await collection.get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Task(
        id: doc.id,
        title: data['title'],
        description: data['description'],
        status: data['status'],
        assignedTo: data['assignedTo'] ?? '',
        updatedBy: data['updatedBy'] ?? '',
        updatedAt: (data['updatedAt'] as Timestamp).toDate(),
        attachments: List<String>.from(data['attachments'] ?? []),
        isSynced: true,
      );
    }).toList();
  }

  Future<Task?> getTask(String id) async {
    final doc = await collection.doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    return Task(
      id: id,
      title: data['title'],
      description: data['description'],
      status: data['status'],
      assignedTo: data['assignedTo'] ?? '',
      updatedBy: data['updatedBy'] ?? '',
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      attachments: List<String>.from(data['attachments'] ?? []),
      isSynced: true,
    );
  }

  Future<void> createOrUpdateTask(Task task) async {
    await collection.doc(task.id).set({
      'title': task.title,
      'description': task.description,
      'status': task.status,
      'assignedTo': task.assignedTo,
      'updatedBy': task.updatedBy,
      'updatedAt': task.updatedAt,
      'attachments': task.attachments,
    });
  }

  Future<void> deleteTask(String taskId) async {
    await collection.doc(taskId).delete();
  }
}
