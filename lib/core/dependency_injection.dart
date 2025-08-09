import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/single_child_widget.dart';

import '../data/datasources/tasks_local_datasource.dart';
import '../data/datasources/tasks_remote_datasource.dart';
import '../data/datasources/file_storage_datasource.dart';
import '../data/models/task_model.dart';
import '../data/repositories/tasks_repository_impl.dart';
import '../domain/usecases/create_task.dart';
import '../domain/usecases/update_task.dart';
import '../domain/usecases/delete_task.dart';
import '../domain/usecases/get_tasks.dart';
import '../domain/usecases/sync_tasks.dart';
import '../presentation/providers/task_provider.dart';
import '../presentation/providers/auth_provider.dart';

// ✅ Remove userId parameter since we'll handle it differently
Future<List<SingleChildWidget>> initDependencies() async {
  // ✅ Initialize Firebase first
  await Firebase.initializeApp();

  await Hive.initFlutter();
  Hive.registerAdapter(TaskModelAdapter());
  var box = await Hive.openBox<TaskModel>('tasks');

  final local = TasksLocalDataSource(box);
  final remote = TasksRemoteDataSource(firestore: FirebaseFirestore.instance);
  final fileStore = FileStorageDataSource(storage: FirebaseStorage.instance);
  final repository = TasksRepositoryImpl(local: local, remote: remote);

  final createTask = CreateTask(repository);
  final updateTask = UpdateTask(repository);
  final deleteTask = DeleteTask(repository);
  final getTasks = GetTasks(repository);
  final syncTasks = SyncTasks(repository);

  return [
    // ✅ Create AuthProvider first (now Firebase is initialized)
    ChangeNotifierProvider(create: (_) => AuthProvider()),

    // ✅ TaskProvider depends on AuthProvider
    ChangeNotifierProxyProvider<AuthProvider, TaskProvider?>(
      create: (context) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        if (authProvider.userId == null) return null;

        return TaskProvider(
          createTaskUseCase: createTask,
          updateTaskUseCase: updateTask,
          deleteTaskUseCase: deleteTask,
          getTasksUseCase: getTasks,
          syncTasksUseCase: syncTasks,
          fileStorage: fileStore,
          connectivity: Connectivity(),
          userId: authProvider.userId!,
        );
      },
      update: (context, authProvider, previous) {
        if (authProvider.userId == null) return null;

        return TaskProvider(
          createTaskUseCase: createTask,
          updateTaskUseCase: updateTask,
          deleteTaskUseCase: deleteTask,
          getTasksUseCase: getTasks,
          syncTasksUseCase: syncTasks,
          fileStorage: fileStore,
          connectivity: Connectivity(),
          userId: authProvider.userId!,
        );
      },
    ),
  ];
}
