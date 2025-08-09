// lib/presentation/screens/add_task_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../../domain/entities/task.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtl = TextEditingController();
  final _descCtl = TextEditingController();
  String _status = 'To Do';
  String? _assignedTo;
  List<File> _files = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _assignedTo = Provider.of<AuthProvider>(context, listen: false).userId;
  }

  @override
  void dispose() {
    _titleCtl.dispose();
    _descCtl.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result != null) {
      setState(() {
        _files = result.paths.whereType<String>().map((p) => File(p)).toList();
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _assignedTo == null) return;

    setState(() => _isSubmitting = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final tasks = Provider.of<TaskProvider>(context, listen: false);

    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleCtl.text.trim(),
      description: _descCtl.text.trim(),
      status: _status,
      assignedTo: _assignedTo!,
      updatedBy: auth.userId!,
      updatedAt: DateTime.now(),
    );
    await tasks.addTask(newTask);

    for (final file in _files) {
      await tasks.addAttachment(newTask, file);
    }

    setState(() => _isSubmitting = false);
    Navigator.pop(context);
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Task')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Title
              TextFormField(
                controller: _titleCtl,
                decoration: _inputDecoration('Title'),
                validator: (v) => v!.isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descCtl,
                decoration: _inputDecoration('Description'),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Enter a description' : null,
              ),
              const SizedBox(height: 16),

              // Status dropdown
              DropdownButtonFormField<String>(
                value: _status,
                decoration: _inputDecoration('Status'),
                items: ['To Do', 'In Progress', 'Done']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _status = v!),
              ),
              const SizedBox(height: 16),

              // Assigned To as text field
              TextFormField(
                initialValue: _assignedTo ?? '',
                decoration: _inputDecoration('Assigned To'),
                onChanged: (value) => _assignedTo = value,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter assignee' : null,
              ),
              const SizedBox(height: 24),

              // File picker
              ElevatedButton.icon(
                icon: const Icon(Icons.attach_file),
                label: Text(
                  _files.isEmpty
                      ? 'Attach Files'
                      : '${_files.length} file(s) selected',
                ),
                onPressed: _pickFiles,
              ),
              const SizedBox(height: 8),

              // File list
              ..._files.map((file) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(file.path.split('/').last),
                  )),

              const SizedBox(height: 32),

              // Submit
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Create Task'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
