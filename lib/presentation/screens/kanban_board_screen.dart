import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/kanban_column.dart';
import 'add_task_screen.dart';
import 'login_screen.dart';

class KanbanBoardScreen extends StatefulWidget {
  const KanbanBoardScreen({super.key});
  @override
  State<KanbanBoardScreen> createState() => _KanbanBoardScreenState();
}

class _KanbanBoardScreenState extends State<KanbanBoardScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final tasksProv = Provider.of<TaskProvider?>(context);

    if (auth.user == null) return LoginScreen();
    if (tasksProv == null) {
      return Scaffold(
        body: Center(
          child: SizedBox(
            width: 50.w,
            height: 50.w,
            child: const CircularProgressIndicator(),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Kanban Board', style: TextStyle(fontSize: 18.sp)),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, size: 20.sp),
            onPressed: () => auth.signOut(),
          ),
          if (tasksProv.isSyncing)
            Padding(
              padding: EdgeInsets.all(8.w),
              child: SizedBox(
                width: 20.w,
                height: 20.w,
                child: const CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            SizedBox(width: 8.w),
            KanbanColumn(status: 'To Do', scrollController: _scrollController),
            SizedBox(width: 8.w),
            KanbanColumn(
                status: 'In Progress', scrollController: _scrollController),
            SizedBox(width: 8.w),
            KanbanColumn(status: 'Done', scrollController: _scrollController),
            SizedBox(width: 8.w),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTaskScreen()),
        ),
        child: Icon(Icons.add, size: 24.sp),
      ),
    );
  }
}
