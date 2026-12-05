import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/board_controller.dart';
import '../models/task.dart';
import '../widgets/task_list_tile.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final titleController = TextEditingController();
  final titleFocus = FocusNode();
  int? editingId;

  @override
  void dispose() {
    titleController.dispose();
    titleFocus.dispose();
    super.dispose();
  }

  void _edit(BoardTask task) {
    setState(() {
      editingId = task.id;
      titleController.text = task.title;
    });
    titleFocus.requestFocus();
  }

  void _clearInput() {
    setState(() {
      editingId = null;
      titleController.clear();
    });
  }

  Future<void> _submit(BoardController board) async {
    if (board.busy) return;

    final title = titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a task title.')));
      return;
    }

    final id = editingId;
    final saved = id == null
        ? await board.addTask(title)
        : await board.updateTask(id, title);
    if (mounted && saved) _clearInput();
  }

  Future<void> _delete(BoardController board, BoardTask task) async {
    final deleted = await board.deleteTask(task.id);
    if (mounted && deleted && editingId == task.id) _clearInput();
  }

  @override
  Widget build(BuildContext context) {
    final board = Provider.of<BoardController>(context);
    final editing = editingId != null;

    return Scaffold(
      appBar: AppBar(title: const Text('LifeBoard')),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: titleController,
                      focusNode: titleFocus,
                      enabled: !board.busy,
                      maxLength: 255,
                      decoration: InputDecoration(
                        labelText: editing ? 'Edit task title' : 'Task title',
                        border: const OutlineInputBorder(),
                        counterText: '',
                      ),
                      onSubmitted: (_) => _submit(board),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 6),
                    child: ElevatedButton(
                      onPressed: board.busy ? null : () => _submit(board),
                      child: Text(editing ? 'Save' : 'Add'),
                    ),
                  ),
                ],
              ),
              if (editing)
                ElevatedButton(
                  onPressed: board.busy ? null : _clearInput,
                  child: const Text('Cancel edit'),
                ),
              if (board.error != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(board.error!),
                ),
              Expanded(
                child: board.tasks.isEmpty
                    ? Center(
                        child: Text(
                          board.busy
                              ? 'Loading tasks…'
                              : board.error == null
                              ? 'No tasks yet.'
                              : '',
                        ),
                      )
                    : ListView.builder(
                        itemCount: board.tasks.length,
                        itemBuilder: (context, index) {
                          final task = board.tasks[index];
                          return TaskListTile(
                            task: task,
                            onToggle: board.busy
                                ? null
                                : () => board.toggleTask(task),
                            onEdit: board.busy ? null : () => _edit(task),
                            onDelete: board.busy
                                ? null
                                : () => _delete(board, task),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
