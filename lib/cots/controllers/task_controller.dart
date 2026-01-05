import 'package:flutter/material.dart';
import '../data/models/task_model.dart';
import '../data/services/task_services.dart';

class TaskController extends ChangeNotifier {
  final TaskService _service = TaskService();
  
  List<Task> tasks = [];
  bool isLoading = false;
  String errorMessage = '';

  Future<void> fetchTasks() async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();
    try {
      tasks = await _service.getTasks();
    } catch (e) {
      errorMessage = e.toString();
      debugPrint("Error fetching: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(Task task) async {
    await _service.addTask(task);
    await fetchTasks();
  }

  Future<void> updateTask(int id, Map<String, dynamic> data) async {
    await _service.updateTask(id, data);
    await fetchTasks();
  }

  Future<void> deleteTask(int id) async {
    await _service.deleteTask(id);
    await fetchTasks();
  }

  List<Task> getFilteredTasks(String filter) {
    if (filter == 'Semua') return tasks;
    return tasks.where((t) => t.status.toUpperCase() == filter.toUpperCase()).toList();
  }
}