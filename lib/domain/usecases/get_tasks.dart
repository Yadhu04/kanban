import '../entities/task.dart';
import '../repositories/tasks_repository.dart';

class GetTasks {
  final TasksRepository repository;
  GetTasks(this.repository);

  Future<List<Task>> call() => repository.getTasks();
}
