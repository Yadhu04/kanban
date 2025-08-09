import '../../domain/entities/task.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../datasources/tasks_local_datasource.dart';
import '../datasources/tasks_remote_datasource.dart';
import '../models/task_model.dart';

class TasksRepositoryImpl implements TasksRepository {
  final TasksLocalDataSource local;
  final TasksRemoteDataSource remote;

  TasksRepositoryImpl({required this.local, required this.remote});

  @override
  Future<List<Task>> getTasks() async {
    final localTasks = await local.getTasks();
    if (localTasks.isNotEmpty) {
      return localTasks.map((t) => t.toEntity()).toList();
    }
    final remoteTasks = await remote.fetchTasks();
    for (var task in remoteTasks) {
      await local.saveTask(TaskModel.fromEntity(task));
    }
    return remoteTasks;
  }

  @override
  Future<void> createTask(Task task) async {
    await local.saveTask(TaskModel.fromEntity(task.copyWith(isSynced: false)));
    await _trySync(task);
  }

  @override
  Future<void> updateTask(Task task) async {
    await local.saveTask(TaskModel.fromEntity(task.copyWith(isSynced: false)));
    await _trySync(task);
  }

  @override
  Future<void> deleteTask(String taskId) async {
    await local.deleteTask(taskId);
    await remote.deleteTask(taskId);
  }

  @override
  Future<void> syncPendingTasks() async {
    final tasks = await local.getTasks();
    for (var task in tasks) {
      if (!task.isSynced) {
        await _trySync(task.toEntity());
      }
    }
  }

  Future<void> _trySync(Task localTask) async {
    try {
      final remoteTask = await remote.getTask(localTask.id);
      if (remoteTask == null) {
        // No remote copy: Just upload
        await remote.createOrUpdateTask(localTask.copyWith(isSynced: true));
        await local.markAsSynced(localTask.id);
        return;
      }
      // Conflict resolution
      Task toSave;
      bool mergedConflict = false;
      if (remoteTask.updatedAt == localTask.updatedAt) {
        // Same time, just upload local
        toSave = localTask.copyWith(isSynced: true);
      } else if (remoteTask.updatedAt.isAfter(localTask.updatedAt)) {
        // Remote newer: last-write-wins
        toSave = remoteTask.copyWith(isSynced: true);
        mergedConflict = true;
      } else {
        // Local newer: last-write-wins OR merge if different fields
        // Here, just merge fields for demo: if different values, prefer newer timestamp OR merge if different field
        toSave = _mergeTasks(localTask, remoteTask);
        mergedConflict = true;
      }
      await remote.createOrUpdateTask(toSave);
      await local.saveTask(TaskModel.fromEntity(toSave));
      await local.markAsSynced(toSave.id);
      // Optionally, return mergedConflict to Provider for notification
    } catch (_) {
      // Offline: skip syncing
    }
  }

  Task _mergeTasks(Task local, Task remote) {
    // For each field, if value differs and timestamps differ, merge
    // Otherwise, last-write-wins for same field
    // For demo: Prefer field with newer timestamp or merge
    final merged = local.copyWith(
      title: local.title != remote.title
          ? (local.updatedAt.isAfter(remote.updatedAt)
              ? local.title
              : remote.title)
          : local.title,
      description: local.description != remote.description
          ? (local.updatedAt.isAfter(remote.updatedAt)
              ? local.description
              : remote.description)
          : local.description,
      status: local.status != remote.status
          ? (local.updatedAt.isAfter(remote.updatedAt)
              ? local.status
              : remote.status)
          : local.status,
      assignedTo: local.assignedTo != remote.assignedTo
          ? (local.updatedAt.isAfter(remote.updatedAt)
              ? local.assignedTo
              : remote.assignedTo)
          : local.assignedTo,
      updatedBy: local.updatedBy != remote.updatedBy
          ? (local.updatedAt.isAfter(remote.updatedAt)
              ? local.updatedBy
              : remote.updatedBy)
          : local.updatedBy,
      updatedAt: DateTime.now(),
      attachments: [
        ...{...remote.attachments, ...local.attachments}
      ],
      isSynced: true,
    );
    return merged;
  }
}
