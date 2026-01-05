import 'package:cots/cots/data/models/task_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../controllers/task_controller.dart';
import '../../data/models/task_model.dart';
import '../../design_system/styles.dart';

class TaskDetailPage extends StatefulWidget {
  final TaskController controller;
  final Task task;

  const TaskDetailPage({super.key, required this.controller, required this.task});

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  late TextEditingController _noteCtrl;
  late bool _isDone;

  @override
  void initState() {
    super.initState();
    _noteCtrl = TextEditingController(text: widget.task.note);
    _isDone = widget.task.isDone;
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    try {
      // Update Gabungan (API 3A + 3B/3C)
      await widget.controller.updateTask(widget.task.id!, {
        'note': _noteCtrl.text,
        'is_done': _isDone,
        'status': _isDone ? 'SELESAI' : 'BERJALAN', // Update status string juga
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Perubahan disimpan"), backgroundColor: Colors.green));
        Navigator.pop(context); // Kembali ke list
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e"), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Tugas", style: AppTextStyles.title),
        centerTitle: true,
        actions: [
          // Opsi Hapus (Tambahan Fitur agar rapi)
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
            onPressed: () async {
              await widget.controller.deleteTask(widget.task.id!);
              if(context.mounted) Navigator.pop(context);
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Header Info ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.task.title, style: AppTextStyles.title),
                  const SizedBox(height: 8),
                  Text("Mata Kuliah", style: AppTextStyles.body.copyWith(color: AppColors.muted)),
                  Text(widget.task.course, style: AppTextStyles.section),
                  const SizedBox(height: 12),
                  Text("Deadline", style: AppTextStyles.body.copyWith(color: AppColors.muted)),
                  Text(DateFormat('d MMM yyyy').format(DateTime.parse(widget.task.deadline)), style: AppTextStyles.section),
                  const SizedBox(height: 12),
                  // Badge Status
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: _isDone ? Colors.green.withOpacity(0.2) : Colors.blue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _isDone ? "SELESAI" : "BERJALAN",
                      style: TextStyle(color: _isDone ? Colors.green : Colors.blue, fontWeight: FontWeight.bold),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- Penyelesaian (Checkbox) [cite: 52] ---
            const Text("Penyelesaian", style: AppTextStyles.section),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: CheckboxListTile(
                title: const Text("Tugas sudah selesai"),
                subtitle: const Text("Centang jika tugas sudah final"),
                value: _isDone,
                activeColor: AppColors.primary,
                onChanged: (val) {
                  setState(() {
                    _isDone = val ?? false;
                  });
                },
              ),
            ),
            const SizedBox(height: 24),

            // --- Catatan (Note) [cite: 57] ---
            const Text("Catatan", style: AppTextStyles.section),
            const SizedBox(height: 8),
            TextField(
              controller: _noteCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Tambahkan catatan...",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: _saveChanges,
          child: const Text("Simpan Perubahan", style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}