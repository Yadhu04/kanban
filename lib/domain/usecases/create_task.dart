import '../entities/task.dart';
import '../repositories/tasks_repository.dart';

class CreateTask {
  final TasksRepository repository;
  CreateTask(this.repository);

  Future<void> call(Task task) => repository.createTask(task);
}
