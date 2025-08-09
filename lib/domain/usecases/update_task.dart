import '../entities/task.dart';
import '../repositories/tasks_repository.dart';

class UpdateTask {
  final TasksRepository repository;
  UpdateTask(this.repository);

  Future<void> call(Task task) => repository.updateTask(task);
}
