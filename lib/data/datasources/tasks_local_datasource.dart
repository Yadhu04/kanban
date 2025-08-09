import 'package:hive/hive.dart';
import '../models/task_model.dart';

class TasksLocalDataSource {
  final Box<TaskModel> box;
  TasksLocalDataSource(this.box);

  Future<List<TaskModel>> getTasks() async => box.values.toList();

  Future<void> saveTask(TaskModel task) async => await box.put(task.id, task);

  Future<void> deleteTask(String id) async => await box.delete(id);

  Future<void> markAsSynced(String id) async {
    final task = box.get(id);
    if (task != null) {
      task.isSynced = true;
      await task.save();
    }
  }
}
