import 'package:flutter/material.dart';
import '../../controllers/task_controller.dart';
import '../../data/models/task_model.dart';
import '../../design_system/styles.dart';

class AddTaskPage extends StatefulWidget {
  final TaskController controller;
  const AddTaskPage({super.key, required this.controller});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _titleCtrl = TextEditingController();
  final _courseCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  DateTime? _selectedDate;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateCtrl.text = picked.toIso8601String().split('T')[0];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Tugas"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Judul Tugas", style: AppTextStyles.section),
            TextField(controller: _titleCtrl, decoration: const InputDecoration(hintText: "Masukkan judul tugas")),
            const SizedBox(height: 16),
            
            const Text("Mata Kuliah", style: AppTextStyles.section),
            TextField(controller: _courseCtrl, decoration: const InputDecoration(hintText: "Contoh: Pemrograman Lanjut")),
            const SizedBox(height: 16),
            
            const Text("Deadline", style: AppTextStyles.section),
            TextField(
              controller: _dateCtrl,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(
                hintText: "Pilih tanggal",
                suffixIcon: Icon(Icons.calendar_today),
              ),
            ),
            
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                // Di dalam ElevatedButton onPressed:
                onPressed: () async {
                  // 1. Cek Validasi Input
                  if (_titleCtrl.text.isEmpty || _selectedDate == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Judul dan Tanggal wajib diisi!")),
                    );
                  return;
                }

                try {
                  // 2. Tampilkan Loading (Opsional, agar user tahu sedang proses)
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(child: CircularProgressIndicator()),
                  );

                  final newTask = Task(
                    title: _titleCtrl.text,
                    course: _courseCtrl.text,
                    deadline: _dateCtrl.text, // Pastikan formatnya YYYY-MM-DD
                    status: 'BERJALAN',       // Default value sesuai soal
                    note: '',                 // Kirim string kosong jika tidak ada input note
                    isDone: false,
                  );

                  // 3. Panggil fungsi tambah dari controller
                  await widget.controller.addTask(newTask);

                  // 4. Tutup Loading
                  if (context.mounted) Navigator.pop(context); // Tutup dialog loading
    
                  // 5. Kembali ke halaman sebelumnya
                  if (context.mounted) Navigator.pop(context); // Kembali ke dashboard
    
                  // 6. Beri notifikasi sukses
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(backgroundColor: Colors.green, content: Text("Berhasil disimpan!")),
                  );

                } catch (e) {
                  // 7. JIKA GAGAL: Tutup loading & Munculkan Error Sebenarnya
                  if (context.mounted) Navigator.pop(context); // Tutup dialog loading
    
                  print("ERROR SUPABASE: $e"); // Cek ini di Debug Console!
    
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                    backgroundColor: Colors.red, 
                    content: Text("Gagal menyimpan: $e") // Pesan error akan muncul di layar
                    ),
                  );
                }
              },
                child: const Text("Simpan", style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}