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
        scaffoldBackgroundColor: const Color(0xFFF0F4F8),
        primaryColor: const Color(0xFF1B497A),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B497A)),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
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

  static const Color navyColor = Color(0xFF1B497A);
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
    if (kategori == 'TINGGI') return const Color(0xFFC62828);
    if (kategori == 'SEDANG') return const Color(0xFFEF6C00);
    return const Color(0xFF2E7D32);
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        backgroundColor: Colors.white,
        indicatorColor: navyColor.withOpacity(0.12),
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.edit_note_outlined),
            selectedIcon: Icon(Icons.edit_note, color: navyColor),
            label: 'Input Tugas',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: activeTasks > 0,
              label: Text('$activeTasks'),
              child: const Icon(Icons.list_alt_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: activeTasks > 0,
              label: Text('$activeTasks'),
              child: const Icon(Icons.list_alt, color: navyColor),
            ),
            label: 'Daftar Tugas',
          ),
        ],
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
  final List<String> _opsiKesulitan = ['Mudah', 'Sedang', 'Sulit'];

  static const Color navyColor = Color(0xFF1B497A);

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
        const SnackBar(
          content: Text('Silakan pilih tanggal deadline terlebih dahulu.'),
          backgroundColor: Color(0xFFC62828),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.notifications_active, color: warnaStatus),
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
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: warnaStatus),
              ),
              child: Text(
                'PRIORITAS $kategori',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: warnaStatus,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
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
                backgroundColor: const Color(0xFFD9E2EC),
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
                  fontStyle: FontStyle.italic, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tugas sudah otomatis disimpan ke tab Daftar Tugas.',
              style: TextStyle(fontSize: 12, color: Color(0xFF486581)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetForm();
            },
            child: const Text('Tutup', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _resetForm();
              widget.onGoToList();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: navyColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Lihat Daftar'),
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
    return SingleChildScrollView(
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
                Container(
                  color: navyColor,
                  padding:
                      const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
                  child: const Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.assignment_turned_in_rounded,
                              color: Colors.amber, size: 30),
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
                      SizedBox(height: 6),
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
                        const SizedBox(height: 6),
                        _buildLabel('Nama Tugas'),
                        TextFormField(
                          controller: _namaTugasController,
                          decoration:
                              _inputDecoration('Contoh: Makalah Basis Data'),
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'Nama tugas wajib diisi'
                              : null,
                        ),
                        _buildLabel('Mata Kuliah'),
                        TextFormField(
                          controller: _matkulController,
                          decoration:
                              _inputDecoration('Contoh: Pemrograman Mobile'),
                          validator: (val) => val == null || val.trim().isEmpty
                              ? 'Mata kuliah wajib diisi'
                              : null,
                        ),
                        _buildLabel('Tanggal Deadline'),
                        InkWell(
                          onTap: _pickDeadline,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: const Color(0xFFD9E2EC)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _selectedDeadline == null
                                      ? 'Pilih tanggal deadline'
                                      : widget.formatDate(_selectedDeadline!),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: _selectedDeadline == null
                                        ? const Color(0xFF9AA5B1)
                                        : const Color(0xFF102A43),
                                  ),
                                ),
                                const Icon(Icons.calendar_today,
                                    size: 18, color: navyColor),
                              ],
                            ),
                          ),
                        ),
                        _buildLabel('Tingkat Kesulitan'),
                        DropdownButtonFormField<String>(
                          value: _kesulitan,
                          decoration: _inputDecoration(''),
                          items: _opsiKesulitan
                              .map((item) => DropdownMenuItem(
                                  value: item, child: Text(item)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _kesulitan = val);
                          },
                        ),
                        _buildLabel('Bobot Nilai (%)'),
                        TextFormField(
                          controller: _bobotController,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: _inputDecoration('Contoh: 25'),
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
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _hitungDanSimpan,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: navyColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Cek & Simpan Prioritas',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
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
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w500),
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

  static const Color navyColor = Color(0xFF1B497A);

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

  Widget _buildStatCard(String label, int value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF486581)),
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
          color: navyColor,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          child: const Text(
            'Daftar Prioritas Tugas',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Row(
            children: [
              _buildStatCard('Total', total, navyColor),
              const SizedBox(width: 10),
              _buildStatCard('Mendesak', tinggi, const Color(0xFFC62828)),
              const SizedBox(width: 10),
              _buildStatCard('Selesai', selesai, const Color(0xFF2E7D32)),
            ],
          ),
        ),
        SizedBox(
          height: 44,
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
                selectedColor: navyColor,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF243B53),
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => onFilterChanged(f),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada tugas pada kategori ini.',
                    style: TextStyle(color: Color(0xFF627D98), fontSize: 14),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final task = filtered[index];
                    final warna = getKategoriColor(task.kategori);
                    final sisa = task.sisaHari;
                    final teksSisa = sisa < 0
                        ? 'Lewat ${sisa.abs()} hari'
                        : (sisa == 0 ? 'Hari ini!' : '$sisa hari lagi');

                    return Card(
                      color: Colors.white,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: task.isDone
                              ? Colors.grey.shade300
                              : warna.withOpacity(0.35),
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        leading: Checkbox(
                          value: task.isDone,
                          activeColor: const Color(0xFF2E7D32),
                          onChanged: (_) => onToggleDone(task.id),
                        ),
                        title: Text(
                          task.namaTugas,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            decoration:
                                task.isDone ? TextDecoration.lineThrough : null,
                            color: task.isDone
                                ? Colors.grey
                                : const Color(0xFF102A43),
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${task.matkul} • Bobot ${task.bobot}%'),
                            const SizedBox(height: 2),
                            Text(
                              'Deadline: ${formatDate(task.deadline)} ($teksSisa)',
                              style: TextStyle(
                                fontSize: 12,
                                color: !task.isDone && sisa <= 1
                                    ? const Color(0xFFC62828)
                                    : const Color(0xFF627D98),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: warna.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${task.kategori} • Skor ${task.skor}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: warna,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.redAccent),
                          onPressed: () => onDelete(task.id),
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