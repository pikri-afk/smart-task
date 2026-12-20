import 'package:flutter/material.dart';

void main() {
  runApp(const SmartTaskApp());
}

class SmartTaskApp extends StatelessWidget {
  const SmartTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartTask',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF0F4F8),
        primaryColor: const Color(0xFF1B497A),
        useMaterial3: true,
      ),
      home: const TaskPriorityFormScreen(),
    );
  }
}

class TaskPriorityFormScreen extends StatefulWidget {
  const TaskPriorityFormScreen({super.key});

  @override
  State<TaskPriorityFormScreen> createState() => _TaskPriorityFormScreenState();
}

class _TaskPriorityFormScreenState extends State<TaskPriorityFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _namaTugasController = TextEditingController();
  final _matkulController = TextEditingController();
  final _sisaHariController = TextEditingController();
  final _bobotController = TextEditingController();

  String _kesulitan = 'Sedang';
  final List<String> _opsiKesulitan = ['Mudah', 'Sedang', 'Sulit'];

  static const Color navyColor = Color(0xFF1B497A);

  @override
  void dispose() {
    _namaTugasController.dispose();
    _matkulController.dispose();
    _sisaHariController.dispose();
    _bobotController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _namaTugasController.clear();
    _matkulController.clear();
    _sisaHariController.clear();
    _bobotController.clear();
    setState(() {
      _kesulitan = 'Sedang';
    });
  }

  void _hitungPrioritas() {
    if (!_formKey.currentState!.validate()) return;

    final String namaTugas = _namaTugasController.text.trim();
    final String matkul = _matkulController.text.trim();
    final int sisaHari = int.parse(_sisaHariController.text.trim());
    final double bobot = double.parse(_bobotController.text.trim());

    // Logika sederhana penentuan skor prioritas
    double skor = 0;

    // 1. Berdasarkan sisa hari (makin dekat makin tinggi skor)
    if (sisaHari <= 1) {
      skor += 50;
    } else if (sisaHari <= 3) {
      skor += 35;
    } else if (sisaHari <= 7) {
      skor += 20;
    } else {
      skor += 10;
    }

    // 2. Berdasarkan tingkat kesulitan
    if (_kesulitan == 'Sulit') {
      skor += 30;
    } else if (_kesulitan == 'Sedang') {
      skor += 20;
    } else {
      skor += 10;
    }

    // 3. Berdasarkan bobot nilai
    if (bobot >= 30) {
      skor += 20;
    } else if (bobot >= 15) {
      skor += 12;
    } else {
      skor += 5;
    }

    // Klasifikasi prioritas & saran pengingat
    String kategori;
    Color warnaStatus;
    String saran;

    if (skor >= 75) {
      kategori = 'PRIORITAS TINGGI';
      warnaStatus = const Color(0xFFC62828);
      saran = 'Kerjakan sekarang! Atur pengingat setiap 6 jam hingga selesai.';
    } else if (skor >= 50) {
      kategori = 'PRIORITAS SEDANG';
      warnaStatus = const Color(0xFFEF6C00);
      saran = 'Cicil hari ini. Atur pengingat H-1 sebelum deadline.';
    } else {
      kategori = 'PRIORITAS RENDAH';
      warnaStatus = const Color(0xFF2E7D32);
      saran = 'Masih aman. Cukup atur pengingat 2 hari sebelum deadline.';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.notifications_active, color: warnaStatus),
            const SizedBox(width: 8),
            const Text('Hasil Prioritas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: warnaStatus.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: warnaStatus),
              ),
              child: Text(
                kategori,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: warnaStatus,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('Tugas: $namaTugas', style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('Mata Kuliah: $matkul'),
            Text('Deadline: $sisaHari hari lagi'),
            Text('Kesulitan: $_kesulitan | Bobot: $bobot%'),
            Text('Skor Prioritas: ${skor.toInt()} / 100'),
            const SizedBox(height: 12),
            Text(
              'Pengingat: $saran',
              style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black87),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: navyColor)),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9AA5B1), fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD9E2EC)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFD9E2EC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: navyColor, width: 1.5),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 14),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: Color(0xFF243B53),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Biru Tua mirip SmartScholar
                    Container(
                      color: navyColor,
                      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                      child: const Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.assignment_turned_in_rounded, color: Colors.amber, size: 30),
                              SizedBox(width: 10),
                              Text(
                                'SmartTask',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Sistem Pengingat Prioritas Tugas Mahasiswa',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFFD9E2EC),
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Isi Form
                    Padding(
                      padding: const EdgeInsets.all(22),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Input Data Tugas',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF102A43),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Silakan masukkan detail tugas kuliah.',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontStyle: FontStyle.italic,
                                color: Color(0xFF627D98),
                              ),
                            ),
                            const SizedBox(height: 8),

                            _buildLabel('Nama Tugas'),
                            TextFormField(
                              controller: _namaTugasController,
                              decoration: _inputDecoration('Contoh: Makalah Basis Data'),
                              validator: (val) =>
                                  val == null || val.trim().isEmpty ? 'Nama tugas wajib diisi' : null,
                            ),

                            _buildLabel('Mata Kuliah'),
                            TextFormField(
                              controller: _matkulController,
                              decoration: _inputDecoration('Contoh: Pemrograman Mobile'),
                              validator: (val) =>
                                  val == null || val.trim().isEmpty ? 'Mata kuliah wajib diisi' : null,
                            ),

                            _buildLabel('Sisa Hari Menuju Deadline'),
                            TextFormField(
                              controller: _sisaHariController,
                              keyboardType: TextInputType.number,
                              decoration: _inputDecoration('Contoh: 2'),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) return 'Wajib diisi';
                                if (int.tryParse(val.trim()) == null || int.parse(val.trim()) < 0) {
                                  return 'Masukkan angka valid (0 atau lebih)';
                                }
                                return null;
                              },
                            ),

                            _buildLabel('Tingkat Kesulitan'),
                            DropdownButtonFormField<String>(
                              value: _kesulitan,
                              decoration: _inputDecoration(''),
                              items: _opsiKesulitan
                                  .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _kesulitan = val);
                              },
                            ),

                            _buildLabel('Bobot Nilai (%)'),
                            TextFormField(
                              controller: _bobotController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: _inputDecoration('Contoh: 25'),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) return 'Wajib diisi';
                                final num = double.tryParse(val.trim());
                                if (num == null || num < 0 || num > 100) {
                                  return 'Masukkan angka 0 - 100';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 24),

                            // Tombol Utama
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _hitungPrioritas,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: navyColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Cek Prioritas Tugas',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            // Tombol Sekunder (Reset)
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: ElevatedButton(
                                onPressed: _resetForm,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF627D98),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Reset Formulir',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}