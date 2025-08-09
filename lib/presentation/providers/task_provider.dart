import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../domain/entities/task.dart';
import '../../domain/usecases/create_task.dart';
import '../../domain/usecases/update_task.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/get_tasks.dart';
import '../../domain/usecases/sync_tasks.dart';
import '../../data/datasources/file_storage_datasource.dart';

class TaskProvider extends ChangeNotifier {
  final CreateTask createTaskUseCase;
  final UpdateTask updateTaskUseCase;
  final DeleteTask deleteTaskUseCase;
  final GetTasks getTasksUseCase;
  final SyncTasks syncTasksUseCase;
  final FileStorageDataSource fileStorage;
  final Connectivity connectivity;
  final String userId;

  List<Task> tasks = [];
  bool isSyncing = false;
  String? conflictMessage;
  Map<String, double> uploadProgress =
      {}; // Track file upload progress per task

  TaskProvider({
    required this.createTaskUseCase,
    required this.updateTaskUseCase,
    required this.deleteTaskUseCase,
    required this.getTasksUseCase,
    required this.syncTasksUseCase,
    required this.fileStorage,
    required this.connectivity,
    required this.userId,
  }) {
    _init();
  }

  void _init() {
    loadTasks();
    connectivity.onConnectivityChanged.listen((status) {
      print('Connectivity changed: $status');
      if (status != ConnectivityResult.none) {
        syncPending();
      }
    });
  }

  Future<void> loadTasks() async {
    tasks = await getTasksUseCase();
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    final taskWithUser = task.copyWith(
      assignedTo: userId,
      updatedBy: userId,
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await createTaskUseCase(taskWithUser);
    await loadTasks();
  }

  Future<void> updateTask(Task task) async {
    final updatedTask = task.copyWith(
      updatedBy: userId,
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await updateTaskUseCase(updatedTask);
    await loadTasks();
  }

  Future<void> deleteTask(String taskId) async {
    await deleteTaskUseCase(taskId);
    await loadTasks();
  }

  Future<void> moveTask(Task task, String newStatus) async {
    final updated = task.copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
      updatedBy: userId,
      isSynced: false,
    );
    await updateTask(updated);
  }

  Future<void> addAttachment(Task task, File file) async {
    // Save locally with file path first (for offline support)
    final updatedLocal = task.copyWith(
      attachments: [...task.attachments, file.path],
      updatedAt: DateTime.now(),
      updatedBy: userId,
      isSynced: false,
    );
    await updateTask(updatedLocal);

    try {
      // Track upload progress
      uploadProgress[task.id] = 0.0;
      notifyListeners();

      final url = await fileStorage.uploadAttachment(task.id, file, (progress) {
        uploadProgress[task.id] = progress;
        notifyListeners();
      });

      // Replace local file path with download URL
      final updatedWithUrl = updatedLocal.copyWith(
        attachments: [
          ...updatedLocal.attachments.where((a) => a != file.path),
          url,
        ],
        isSynced: false,
        updatedAt: DateTime.now(),
        updatedBy: userId,
      );

      await updateTask(updatedWithUrl);

      // Remove from progress tracking
      uploadProgress.remove(task.id);
      notifyListeners();
    } catch (error) {
      // Upload failed - file stays as local path and will retry on sync
      uploadProgress.remove(task.id);
      notifyListeners();
      debugPrint('File upload failed: $error');
    }
  }

  Future<void> syncPending() async {
    if (isSyncing) return; // Prevent multiple sync operations

    isSyncing = true;
    notifyListeners();

    try {
      await syncTasksUseCase();

      // Sync any pending file uploads
      await _syncPendingAttachments();

      await loadTasks();
    } catch (error) {
      debugPrint('Sync failed: $error');
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _syncPendingAttachments() async {
    for (var task in tasks) {
      if (!task.isSynced &&
          task.attachments.any((a) => !a.startsWith('http'))) {
        // Task has local file paths that need uploading
        List<String> updatedAttachments = [];
        bool hasChanges = false;

        for (String attachment in task.attachments) {
          if (!attachment.startsWith('http')) {
            // This is a local file path - try to upload
            try {
              final file = File(attachment);
              if (await file.exists()) {
                final url =
                    await fileStorage.uploadAttachment(task.id, file, null);
                updatedAttachments.add(url);
                hasChanges = true;
              } else {
                // File doesn't exist locally - skip it
                debugPrint('Local file not found: $attachment');
              }
            } catch (error) {
              // Upload failed - keep local path
              updatedAttachments.add(attachment);
              debugPrint('Failed to upload attachment: $error');
            }
          } else {
            // Already a URL - keep it
            updatedAttachments.add(attachment);
          }
        }

        if (hasChanges) {
          final updatedTask = task.copyWith(
            attachments: updatedAttachments,
            updatedAt: DateTime.now(),
            updatedBy: userId,
            isSynced: false,
          );
          await updateTask(updatedTask);
        }
      }
    }
  }

  void notifyConflict(String message) {
    conflictMessage = message;
    notifyListeners();
  }

  void clearConflictMessage() {
    conflictMessage = null;
    notifyListeners();
  }

  // Helper methods for UI
  List<Task> getTasksByStatus(String status) {
    return tasks.where((task) => task.status == status).toList();
  }

  List<Task> getMyTasks() {
    return tasks.where((task) => task.assignedTo == userId).toList();
  }

  bool isTaskUnsynced(Task task) {
    return !task.isSynced || task.attachments.any((a) => !a.startsWith('http'));
  }

  double? getUploadProgress(String taskId) {
    return uploadProgress[taskId];
  }

  // Force refresh from remote (useful for testing sync)
  Future<void> forceRefresh() async {
    await syncPending();
  }
}
