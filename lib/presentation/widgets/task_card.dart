import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../domain/entities/task.dart';
import '../providers/task_provider.dart';
import '../screens/edit_task_screen.dart'; // <-- We'll create this

class TaskCard extends StatelessWidget {
  final Task task;
  const TaskCard({super.key, required this.task});

  Color _statusColor(String status) {
    switch (status) {
      case 'To Do':
        return Colors.orange;
      case 'In Progress':
        return Colors.blue;
      case 'Done':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context, listen: false);
    bool isUnsynced =
        !task.isSynced || task.attachments.any((a) => !a.startsWith('http'));

    return Container(
      margin: EdgeInsets.symmetric(vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 6.r,
            offset: const Offset(0, 3),
          )
        ],
        border: Border(
          left: BorderSide(color: _statusColor(task.status), width: 5.w),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Top row: title + menu
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, size: 20.sp),
                  onSelected: (value) {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditTaskScreen(task: task),
                        ),
                      );
                    } else if (value == 'delete') {
                      provider.deleteTask(task.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Task deleted')),
                      );
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 18),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 18, color: Colors.redAccent),
                          SizedBox(width: 8),
                          Text('Delete'),
                        ],
                      ),
                    )
                  ],
                ),
              ],
            ),

            SizedBox(height: 4.h),

            /// Description
            Text(
              task.description,
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[700]),
            ),

            SizedBox(height: 6.h),

            /// Meta info
            Text(
              'Assigned: ${task.assignedTo}  |  Updated by: ${task.updatedBy}',
              style: TextStyle(fontSize: 11.sp, color: Colors.grey[500]),
            ),

            SizedBox(height: 6.h),

            /// Attachments
            if (task.attachments.isNotEmpty) ...[
              Divider(height: 12.h),
              ...task.attachments.map((a) {
                final isLocal = !a.startsWith('http');
                return Row(
                  children: [
                    Icon(isLocal ? Icons.cloud_off : Icons.cloud_done,
                        size: 14.sp),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        a.split('/').last,
                        style: TextStyle(fontSize: 10.sp),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                );
              }),
            ],

            /// Action buttons (attachment + sync icon)
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.attach_file, size: 18.sp),
                  onPressed: () async {
                    final result = await FilePicker.platform
                        .pickFiles(allowMultiple: true);
                    if (result != null) {
                      for (var file in result.files) {
                        if (file.path != null) {
                          provider.addAttachment(task, File(file.path!));
                        }
                      }
                    }
                  },
                ),
                if (isUnsynced)
                  Icon(Icons.sync, color: Colors.orange, size: 16.sp),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
