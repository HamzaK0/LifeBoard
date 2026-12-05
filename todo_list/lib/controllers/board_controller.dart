import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/task.dart';

class BoardController extends ChangeNotifier {
  // Use 10.0.2.2 in the API URL when running on an Android emulator.
  static const baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://127.0.0.1:8080/todo_api',
  );

  List<BoardTask> tasks = [];
  bool busy = false;
  String? error;

  Future<void> loadTasks() async {
    if (busy) return;

    busy = true;
    error = null;
    notifyListeners();
    try {
      await _fetchTasks();
    } catch (_) {
      error = 'Could not load tasks.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> _fetchTasks() async {
    final response = await http
        .get(Uri.parse('$baseUrl/get_tasks.php'))
        .timeout(const Duration(seconds: 10));
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode != 200 || data['success'] != true) {
      throw Exception('Could not load tasks');
    }
    final updatedTasks = <BoardTask>[];
    for (final item in data['tasks']) {
      updatedTasks.add(BoardTask.fromApi(item));
    }
    tasks = updatedTasks;
  }

  Future<bool> addTask(String title) {
    return _save('add_task.php', {'title': title});
  }

  Future<bool> updateTask(int id, String title) {
    return _save('update_task.php', {'id': '$id', 'title': title});
  }

  Future<bool> toggleTask(BoardTask task) {
    return _save('update_status.php', {
      'id': '${task.id}',
      'status': task.completed ? '0' : '1',
    });
  }

  Future<bool> deleteTask(int id) {
    return _save('delete_task.php', {'id': '$id'});
  }

  Future<bool> _save(String endpoint, Map<String, String> fields) async {
    if (busy) return false;

    busy = true;
    error = null;
    notifyListeners();
    bool saved = false;
    try {
      final response = await http
          .post(Uri.parse('$baseUrl/$endpoint'), body: fields)
          .timeout(const Duration(seconds: 10));
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode != 200 || data['success'] != true) {
        error = data['message'] as String? ?? 'Could not save the change.';
        return false;
      }
      saved = true;
      await _fetchTasks();
    } catch (_) {
      error = saved
          ? 'Change saved. Could not refresh tasks.'
          : 'Could not confirm the change.';
    } finally {
      busy = false;
      notifyListeners();
    }
    return saved;
  }
}
