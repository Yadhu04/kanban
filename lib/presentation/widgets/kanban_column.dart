import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/task.dart';
import '../providers/task_provider.dart';
import 'task_card.dart';

class KanbanColumn extends StatelessWidget {
  final String status;
  final ScrollController scrollController;
  const KanbanColumn({
    super.key,
    required this.status,
    required this.scrollController,
  });

  void _maybeScroll(DragUpdateDetails details) {
    final position = details.globalPosition.dx;
    const edgeThreshold = 50.0;
    final maxScroll = scrollController.position.maxScrollExtent;
    final current = scrollController.offset;
    final screenWidth =
        MediaQueryData.fromView(WidgetsBinding.instance.window).size.width;
    if (position > screenWidth - edgeThreshold) {
      scrollController.jumpTo((current + 20).clamp(0.0, maxScroll));
    } else if (position < edgeThreshold) {
      scrollController.jumpTo((current - 20).clamp(0.0, maxScroll));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context);
    final columnTasks = provider.getTasksByStatus(status);

    return DragTarget<Task>(
      onWillAcceptWithDetails: (DragTargetDetails<Task> details) =>
          details.data.status != status,
      onAcceptWithDetails: (DragTargetDetails<Task> details) =>
          provider.moveTask(details.data, status),
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: 300.w,
          // height: MediaQuery.of(context).size.height - kToolbarHeight - 24.h,
          margin: EdgeInsets.symmetric(vertical: 8.h),
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            // color: candidateData.isNotEmpty
            //     ? Colors.blue.shade100
            //     : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(status,
                  style:
                      TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold)),
              Divider(thickness: 1.h),
              SizedBox(
                height:
                    MediaQuery.of(context).size.height - kToolbarHeight - 100.h,
                child: ListView.builder(
                  itemCount: columnTasks.length,
                  itemBuilder: (context, index) {
                    final task = columnTasks[index];
                    return Draggable<Task>(
                      data: task,
                      feedback: Material(
                        elevation: 4,
                        child:
                            SizedBox(width: 280.w, child: TaskCard(task: task)),
                      ),
                      childWhenDragging:
                          Opacity(opacity: 0.5, child: TaskCard(task: task)),
                      onDragUpdate: _maybeScroll,
                      child: TaskCard(task: task),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
