import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../controllers/task_controller.dart';
import '../../design_system/styles.dart';
import '../add_task/add_task_page.dart';
import '../task_list/task_list_page.dart';    // IMPORT BARU: Halaman Daftar Tugas
import '../task_detail/task_detail_page.dart';  // IMPORT BARU: Halaman Detail Tugas

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final TaskController _controller = TaskController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {}); // Rebuild saat controller berubah
    });
    _controller.fetchTasks();
  }

  @override
  Widget build(BuildContext context) {
    // Hitung ringkasan
    int total = _controller.tasks.length;
    int selesai = _controller.tasks.where((t) => t.isDone).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Beranda", style: AppTextStyles.title),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primary),
            onPressed: () => _controller.fetchTasks(),
          )
        ],
      ),
      body: _controller.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Summary Card ---
                  Row(
                    children: [
                      _buildSummaryCard("Total Tugas", total.toString()),
                      const SizedBox(width: 16),
                      _buildSummaryCard("Selesai", selesai.toString()),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // --- Tugas Terdekat (Header dengan Navigasi ke Daftar Tugas) ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Tugas Terdekat", style: AppTextStyles.section),
                      // NAVIGASI i: Dashboard -> Daftar Tugas
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context, 
                            MaterialPageRoute(builder: (_) => TaskListPage(controller: _controller))
                          );
                        },
                        child: const Text("Lihat Semua", style: TextStyle(color: AppColors.primary)),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // --- List Tugas ---
                  Expanded(
                    child: ListView.builder(
                      itemCount: _controller.tasks.length,
                      itemBuilder: (context, index) {
                        final task = _controller.tasks[index];
                        
                        // NAVIGASI ii: Dashboard -> Detail Tugas
                        return GestureDetector(
                          onTap: () {
                             Navigator.push(
                               context, 
                               MaterialPageRoute(builder: (_) => TaskDetailPage(controller: _controller, task: task))
                             );
                          },
                          child: Card(
                            color: AppColors.surface,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              title: Text(task.title, style: AppTextStyles.section),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(task.course, style: AppTextStyles.body.copyWith(color: AppColors.muted)),
                                  Text(
                                    "Deadline: ${DateFormat('d MMM yyyy').format(DateTime.parse(task.deadline))}",
                                    style: const TextStyle(fontSize: 12, color: AppColors.danger)
                                  ),
                                ],
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: task.isDone ? Colors.green.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  task.status,
                                  style: TextStyle(
                                    color: task.isDone ? Colors.green : Colors.blue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
      // NAVIGASI iii: Dashboard -> Tambah Tugas
      floatingActionButton: SizedBox(
        width: double.infinity,
        height: 48,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => AddTaskPage(controller: _controller)));
            },
            child: const Text("Tambah Tugas", style: TextStyle(color: Colors.white)),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildSummaryCard(String title, String count) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.body),
            const SizedBox(height: 8),
            Text(count, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}