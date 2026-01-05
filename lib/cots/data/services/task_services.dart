import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/task_model.dart';

class TaskService {
  final _supabase = Supabase.instance.client;

  // GET ALL
  Future<List<Task>> getTasks() async {
    final response = await _supabase.from('tasks').select().order('deadline', ascending: true);
    return (response as List).map((e) => Task.fromJson(e)).toList();
  }

  // POST
  Future<void> addTask(Task task) async {
    await _supabase.from('tasks').insert(task.toJson());
  }

  // PATCH (Generic untuk API 3A, 3B, 3C)
  // Memungkinkan update status, is_done, atau note sekaligus
  Future<void> updateTask(int id, Map<String, dynamic> data) async {
    await _supabase.from('tasks').update(data).eq('id', id);
  }

  // DELETE (Opsional, untuk kebersihan data)
  Future<void> deleteTask(int id) async {
    await _supabase.from('tasks').delete().eq('id', id);
  }
}