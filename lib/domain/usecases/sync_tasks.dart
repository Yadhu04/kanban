import '../repositories/tasks_repository.dart';

class SyncTasks {
  final TasksRepository repository;
  SyncTasks(this.repository);

  Future<void> call() => repository.syncPendingTasks();
}
