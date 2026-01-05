import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../controllers/task_controller.dart';
import '../../data/models/task_model.dart';
import '../../design_system/styles.dart';
import '../task_detail/task_detail_page.dart';
import '../add_task/add_task_page.dart';

class TaskListPage extends StatefulWidget {
  final TaskController controller;
  const TaskListPage({super.key, required this.controller});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  String _selectedFilter = 'Semua';
  final List<String> _filters = ['Semua', 'Berjalan', 'Selesai', 'Terlambat'];

  @override
  Widget build(BuildContext context) {
    // Ambil data yang sudah difilter dari controller
    final filteredList = widget.controller.getFilteredTasks(_selectedFilter);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Tugas", style: AppTextStyles.title),
        centerTitle: true,
        actions: [
           // Tombol Tambah Kecil di header sesuai desain 
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => AddTaskPage(controller: widget.controller)));
            },
          )
        ],
      ),
      body: Column(
        children: [
          // --- Search Bar (Visual Only) ---
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Cari tugas atau mata kuliah...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),

          // --- Filter Chips ---
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _filters.map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : AppColors.text),
                    backgroundColor: Colors.white,
                    onSelected: (val) {
                      setState(() => _selectedFilter = filter);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // --- Task List ---
          Expanded(
            child: filteredList.isEmpty
                ? const Center(child: Text("Tidak ada tugas"))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final task = filteredList[index];
                      return _buildTaskCard(task);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Task task) {
    return GestureDetector(
      onTap: () {
        // Navigasi ke Detail Tugas saat card diklik
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TaskDetailPage(controller: widget.controller, task: task)),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: AppColors.surface,
        elevation: 0, // Flat style sesuai desain
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Indikator Bulat Warna
              Icon(Icons.circle, size: 12, color: task.isDone ? AppColors.primary : Colors.orange),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.title, style: AppTextStyles.section),
                    const SizedBox(height: 4),
                    Text(task.course, style: AppTextStyles.body.copyWith(color: AppColors.muted)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    DateFormat('d MMM').format(DateTime.parse(task.deadline)),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.muted),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}