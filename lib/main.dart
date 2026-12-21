import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        primaryColor: const Color(0xFF4F46E5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          primary: const Color(0xFF4F46E5),
        ),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class AppColors {
  static const Color deepIndigo = Color(0xFF312E81);
  static const Color electricIndigo = Color(0xFF4F46E5);
  static const Color softViolet = Color(0xFF7C3AED);
  static const Color bgLight = Color(0xFFF8FAFC);

  static const Color highCoral = Color(0xFFF43F5E);
  static const Color medAmber = Color(0xFFF59E0B);
  static const Color lowEmerald = Color(0xFF10B981);

  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);
}

class TaskItem {
  final String id;
  final String namaTugas;
  final String matkul;
  final DateTime deadline;
  final String kesulitan;
  final double bobot;
  final int skor;
  final String kategori;
  bool isDone;

  TaskItem({
    required this.id,
    required this.namaTugas,
    required this.matkul,
    required this.deadline,
    required this.kesulitan,
    required this.bobot,
    required this.skor,
    required this.kategori,
    this.isDone = false,
  });

  int get sisaHari {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(deadline.year, deadline.month, deadline.day);
    return target.difference(today).inDays;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'namaTugas': namaTugas,
        'matkul': matkul,
        'deadline': deadline.toIso8601String(),
        'kesulitan': kesulitan,
        'bobot': bobot,
        'skor': skor,
        'kategori': kategori,
        'isDone': isDone,
      };

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
        id: json['id'],
        namaTugas: json['namaTugas'],
        matkul: json['matkul'],
        deadline: DateTime.parse(json['deadline']),
        kesulitan: json['kesulitan'],
        bobot: (json['bobot'] as num).toDouble(),
        skor: json['skor'],
        kategori: json['kategori'],
        isDone: json['isDone'] ?? false,
      );
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  List<TaskItem> _tasks = [];
  String _selectedFilter = 'Semua';

  static const String _storageKey = 'smart_task_items_v1';

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      setState(() {
        _tasks = decoded.map((e) => TaskItem.fromJson(e)).toList();
        _sortTasks();
      });
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_tasks.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  void _sortTasks() {
    _tasks.sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      if (b.skor != a.skor) return b.skor.compareTo(a.skor);
      return a.deadline.compareTo(b.deadline);
    });
  }

  void _addTask(TaskItem task) {
    setState(() {
      _tasks.add(task);
      _sortTasks();
    });
    _saveTasks();
  }

  void _toggleDone(String id) {
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        _tasks[index].isDone = !_tasks[index].isDone;
        _sortTasks();
      }
    });
    _saveTasks();
  }

  void _deleteTask(String id) {
    setState(() {
      _tasks.removeWhere((t) => t.id == id);
    });
    _saveTasks();
  }

  Color _getKategoriColor(String kategori) {
    if (kategori == 'TINGGI') return AppColors.highCoral;
    if (kategori == 'SEDANG') return AppColors.medAmber;
    return AppColors.lowEmerald;
  }

  String _formatDate(DateTime date) {
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${date.day} ${bulan[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final activeTasks = _tasks.where((t) => !t.isDone).length;

    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SafeArea(
        child: _selectedIndex == 0
            ? TaskFormTab(
                onTaskAdded: _addTask,
                onGoToList: () => setState(() => _selectedIndex = 1),
                getKategoriColor: _getKategoriColor,
                formatDate: _formatDate,
              )
            : TaskListTab(
                tasks: _tasks,
                selectedFilter: _selectedFilter,
                onFilterChanged: (val) => setState(() => _selectedFilter = val),
                onToggleDone: _toggleDone,
                onDelete: _deleteTask,
                getKategoriColor: _getKategoriColor,
                formatDate: _formatDate,
              ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: NavigationBar(
          height: 68,
          selectedIndex: _selectedIndex,
          backgroundColor: Colors.white,
          elevation: 0,
          indicatorColor: AppColors.electricIndigo.withOpacity(0.12),
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.edit_note_outlined, color: AppColors.textMuted),
              selectedIcon: Icon(Icons.edit_note_rounded,
                  color: AppColors.electricIndigo),
              label: 'Input Tugas',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: activeTasks > 0,
                backgroundColor: AppColors.highCoral,
                label: Text('$activeTasks'),
                child:
                    const Icon(Icons.checklist_rounded, color: AppColors.textMuted),
              ),
              selectedIcon: Badge(
                isLabelVisible: activeTasks > 0,
                backgroundColor: AppColors.highCoral,
                label: Text('$activeTasks'),
                child: const Icon(Icons.checklist_rounded,
                    color: AppColors.electricIndigo),
              ),
              label: 'Daftar Tugas',
            ),
          ],
        ),
      ),
    );
  }
}

class TaskFormTab extends StatefulWidget {
  final void Function(TaskItem) onTaskAdded;
  final VoidCallback onGoToList;
  final Color Function(String) getKategoriColor;
  final String Function(DateTime) formatDate;

  const TaskFormTab({
    super.key,
    required this.onTaskAdded,
    required this.onGoToList,
    required this.getKategoriColor,
    required this.formatDate,
  });

  @override
  State<TaskFormTab> createState() => _TaskFormTabState();
}

class _TaskFormTabState extends State<TaskFormTab> {
  final _formKey = GlobalKey<FormState>();
  final _namaTugasController = TextEditingController();
  final _matkulController = TextEditingController();
  final _bobotController = TextEditingController();

  DateTime? _selectedDeadline;
  String _kesulitan = 'Sedang';

  @override
  void dispose() {
    _namaTugasController.dispose();
    _matkulController.dispose();
    _bobotController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _namaTugasController.clear();
    _matkulController.clear();
    _bobotController.clear();
    setState(() {
      _selectedDeadline = null;
      _kesulitan = 'Sedang';
    });
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline ?? now.add(const Duration(days: 2)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDeadline = picked);
    }
  }

  void _hitungDanSimpan() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          content: const Text('Silakan pilih tanggal deadline terlebih dahulu.'),
          backgroundColor: AppColors.highCoral,
        ),
      );
      return;
    }

    final namaTugas = _namaTugasController.text.trim();
    final matkul = _matkulController.text.trim();
    final bobot = double.parse(_bobotController.text.trim());

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sisaHari = DateTime(
      _selectedDeadline!.year,
      _selectedDeadline!.month,
      _selectedDeadline!.day,
    ).difference(today).inDays;

    int skor = 0;
    if (sisaHari <= 1) {
      skor += 50;
    } else if (sisaHari <= 3) {
      skor += 35;
    } else if (sisaHari <= 7) {
      skor += 20;
    } else {
      skor += 10;
    }

    if (_kesulitan == 'Sulit') {
      skor += 30;
    } else if (_kesulitan == 'Sedang') {
      skor += 20;
    } else {
      skor += 10;
    }

    if (bobot >= 30) {
      skor += 20;
    } else if (bobot >= 15) {
      skor += 12;
    } else {
      skor += 5;
    }

    String kategori;
    String saran;
    if (skor >= 75) {
      kategori = 'TINGGI';
      saran = 'Kerjakan sekarang! Atur pengingat setiap 6 jam hingga selesai.';
    } else if (skor >= 50) {
      kategori = 'SEDANG';
      saran = 'Cicil hari ini. Atur pengingat H-1 sebelum deadline.';
    } else {
      kategori = 'RENDAH';
      saran = 'Masih aman. Cukup atur pengingat 2 hari sebelum deadline.';
    }

    final task = TaskItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      namaTugas: namaTugas,
      matkul: matkul,
      deadline: _selectedDeadline!,
      kesulitan: _kesulitan,
      bobot: bobot,
      skor: skor,
      kategori: kategori,
    );

    widget.onTaskAdded(task);
    final warnaStatus = widget.getKategoriColor(kategori);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.notifications_active_rounded, color: warnaStatus),
            const SizedBox(width: 8),
            const Text('Hasil Prioritas',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: warnaStatus),
              ),
              child: Text(
                'PRIORITAS $kategori',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: warnaStatus,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Skor Prioritas',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                Text('$skor / 100',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: warnaStatus)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: skor / 100,
                minHeight: 10,
                backgroundColor: AppColors.borderLight,
                color: warnaStatus,
              ),
            ),
            const SizedBox(height: 14),
            Text('Tugas: $namaTugas',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            Text('Mata Kuliah: $matkul'),
            Text(
                'Deadline: ${widget.formatDate(_selectedDeadline!)} ($sisaHari hari lagi)'),
            Text('Kesulitan: $_kesulitan | Bobot: $bobot%'),
            const SizedBox(height: 10),
            Text(
              'Pengingat: $saran',
              style: const TextStyle(
                  fontStyle: FontStyle.italic, color: AppColors.textDark),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetForm();
            },
            child:
                const Text('Tutup', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _resetForm();
              widget.onGoToList();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.electricIndigo,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Lihat Daftar'),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13.5),
      prefixIcon: Icon(icon, size: 19, color: AppColors.textMuted),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide:
            const BorderSide(color: AppColors.electricIndigo, width: 1.5),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _buildDifficultyChip(String label, Color activeColor) {
    final isSelected = _kesulitan == label;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _kesulitan = label),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: isSelected
                ? activeColor.withOpacity(0.14)
                : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? activeColor : AppColors.borderLight,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? activeColor : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Header Gradasi Indigo-Violet
              Container(
                width: double.infinity,
                height: 185,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.deepIndigo,
                      AppColors.electricIndigo,
                      AppColors.softViolet,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.only(top: 24),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.assignment_turned_in_rounded,
                        color: Colors.amber,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'SmartTask',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Sistem Pengingat Prioritas Tugas Mahasiswa',
                      style: TextStyle(
                        color: Color(0xFFE0E7FF),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              // Card Form Melayang di Atas Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 145, 16, 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.deepIndigo.withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Input Data Tugas',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Masukkan detail tugas kuliah untuk menghitung prioritas.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _buildLabel('Nama Tugas'),
                        TextFormField(
                          controller: _namaTugasController,
                          decoration: _inputDecoration(
                            'Contoh: Makalah Basis Data',
                            Icons.task_alt_rounded,
                          ),
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'Nama tugas wajib diisi'
                              : null,
                        ),
                        _buildLabel('Mata Kuliah'),
                        TextFormField(
                          controller: _matkulController,
                          decoration: _inputDecoration(
                            'Contoh: Pemrograman Mobile',
                            Icons.menu_book_rounded,
                          ),
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'Mata kuliah wajib diisi'
                              : null,
                        ),
                        _buildLabel('Tanggal Deadline'),
                        InkWell(
                          onTap: _pickDeadline,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 13),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: AppColors.borderLight),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded,
                                    size: 18, color: AppColors.textMuted),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _selectedDeadline == null
                                        ? 'Pilih tanggal deadline'
                                        : widget.formatDate(_selectedDeadline!),
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: _selectedDeadline == null
                                          ? const Color(0xFF94A3B8)
                                          : AppColors.textDark,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded,
                                    color: AppColors.textMuted),
                              ],
                            ),
                          ),
                        ),
                        _buildLabel('Tingkat Kesulitan'),
                        Row(
                          children: [
                            _buildDifficultyChip('Mudah', AppColors.lowEmerald),
                            const SizedBox(width: 8),
                            _buildDifficultyChip('Sedang', AppColors.medAmber),
                            const SizedBox(width: 8),
                            _buildDifficultyChip('Sulit', AppColors.highCoral),
                          ],
                        ),
                        _buildLabel('Bobot Nilai (%)'),
                        TextFormField(
                          controller: _bobotController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: _inputDecoration(
                            'Contoh: 25',
                            Icons.percent_rounded,
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Wajib diisi';
                            }
                            final num = double.tryParse(val.trim());
                            if (num == null || num < 0 || num > 100) {
                              return 'Masukkan angka 0 - 100';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Container(
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.electricIndigo,
                                      AppColors.softViolet,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.electricIndigo
                                          .withOpacity(0.3),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton.icon(
                                  onPressed: _hitungDanSimpan,
                                  icon: const Icon(Icons.bolt_rounded,
                                      color: Colors.amber, size: 20),
                                  label: const Text(
                                    'Cek & Simpan',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 1,
                              child: SizedBox(
                                height: 48,
                                child: OutlinedButton(
                                  onPressed: _resetForm,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.textDark,
                                    side: const BorderSide(
                                        color: AppColors.borderLight),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    'Reset',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TaskListTab extends StatelessWidget {
  final List<TaskItem> tasks;
  final String selectedFilter;
  final void Function(String) onFilterChanged;
  final void Function(String) onToggleDone;
  final void Function(String) onDelete;
  final Color Function(String) getKategoriColor;
  final String Function(DateTime) formatDate;

  const TaskListTab({
    super.key,
    required this.tasks,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.onToggleDone,
    required this.onDelete,
    required this.getKategoriColor,
    required this.formatDate,
  });

  Widget _buildStatCard(
      String label, int value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 6),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final tinggi =
        tasks.where((t) => !t.isDone && t.kategori == 'TINGGI').length;
    final selesai = tasks.where((t) => t.isDone).length;

    final filtered = tasks.where((t) {
      if (selectedFilter == 'Semua') return true;
      return t.kategori == selectedFilter.toUpperCase();
    }).toList();

    final filters = ['Semua', 'Tinggi', 'Sedang', 'Rendah'];

    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.deepIndigo,
                AppColors.electricIndigo,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          child: const Row(
            children: [
              Icon(Icons.assignment_turned_in_rounded,
                  color: Colors.amber, size: 26),
              SizedBox(width: 10),
              Text(
                'Daftar Prioritas Tugas',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(
            children: [
              _buildStatCard('Total', total, AppColors.electricIndigo,
                  Icons.assignment_rounded),
              const SizedBox(width: 10),
              _buildStatCard('Mendesak', tinggi, AppColors.highCoral,
                  Icons.error_rounded),
              const SizedBox(width: 10),
              _buildStatCard('Selesai', selesai, AppColors.lowEmerald,
                  Icons.check_circle_rounded),
            ],
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final f = filters[index];
              final isSelected = selectedFilter == f;
              return ChoiceChip(
                label: Text(f),
                selected: isSelected,
                showCheckmark: false,
                selectedColor: AppColors.deepIndigo,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: isSelected
                      ? AppColors.deepIndigo
                      : AppColors.borderLight,
                ),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                onSelected: (_) => onFilterChanged(f),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox_outlined,
                          size: 52, color: Colors.grey.shade400),
                      const SizedBox(height: 8),
                      const Text(
                        'Belum ada tugas pada kategori ini.',
                        style:
                            TextStyle(color: AppColors.textMuted, fontSize: 14),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final task = filtered[index];
                    final warna = getKategoriColor(task.kategori);
                    final sisa = task.sisaHari;
                    final teksSisa = task.isDone
                        ? 'Selesai'
                        : (sisa < 0
                            ? 'Lewat ${sisa.abs()} hari'
                            : (sisa == 0 ? 'Hari ini!' : '$sisa hari lagi'));

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Garis Aksen Warna Kiri
                            Container(width: 5, color: warna),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Checkbox(
                                      value: task.isDone,
                                      activeColor: AppColors.lowEmerald,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      onChanged: (_) => onToggleDone(task.id),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: warna,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              '${task.kategori} • Skor ${task.skor}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            task.namaTugas,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              decoration: task.isDone
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                              color: task.isDone
                                                  ? AppColors.textMuted
                                                  : AppColors.textDark,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${task.matkul} • Bobot ${task.bobot}%',
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.access_time_rounded,
                                                size: 13.5,
                                                color:
                                                    !task.isDone && sisa <= 1
                                                        ? AppColors.highCoral
                                                        : AppColors.textMuted,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Deadline: ${formatDate(task.deadline)} ($teksSisa)',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: !task.isDone &&
                                                          sisa <= 1
                                                      ? AppColors.highCoral
                                                      : AppColors.textMuted,
                                                  fontWeight: !task.isDone &&
                                                          sisa <= 1
                                                      ? FontWeight.w600
                                                      : FontWeight.normal,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: AppColors.highCoral,
                                      ),
                                      onPressed: () => onDelete(task.id),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}