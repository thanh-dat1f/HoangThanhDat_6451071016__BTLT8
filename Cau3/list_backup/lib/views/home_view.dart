import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../controllers/task_controller.dart';
import '../widgets/task_tile.dart';
import '../widgets/empty_state_widget.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TaskController _ctrl    = TaskController();
  final _addCtrl                = TextEditingController();
  List<TaskModel> _tasks        = [];
  bool            _loading      = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final tasks = await _ctrl.getAll();
    setState(() { _tasks = tasks; _loading = false; });
  }

  Future<void> _add() async {
    if (_addCtrl.text.trim().isEmpty) return;
    await _ctrl.add(_addCtrl.text);
    _addCtrl.clear();
    _load();
  }

  Future<void> _export() async {
    try {
      final path = await _ctrl.export();
      _snack('✅ Đã export: $path', Colors.green);
    } catch (e) { _snack('❌ $e', Colors.red); }
  }

  Future<void> _import() async {
    try {
      final count = await _ctrl.import();
      _load();
      _snack('✅ Import $count công việc', Colors.green);
    } catch (e) { _snack('❌ $e', Colors.red); }
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  int get _doneCount => _tasks.where((t) => t.isDone).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('✅ To-Do List'),
        actions: [
          IconButton(icon: const Icon(Icons.upload_file),
              onPressed: _export, tooltip: 'Export JSON'),
          IconButton(icon: const Icon(Icons.download),
              onPressed: _import, tooltip: 'Import JSON'),
        ],
      ),
      body: Column(
        children: [
          // Input thêm task
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _addCtrl,
                    decoration: InputDecoration(
                      hintText: 'Nhập công việc...',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _add,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          // Thống kê
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.orange.shade50,
            child: Text(
              'Hoàn thành: $_doneCount / ${_tasks.length}',
              style: TextStyle(
                  color: Colors.orange.shade800,
                  fontWeight: FontWeight.bold),
            ),
          ),
          // Danh sách
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _tasks.isEmpty
                ? const EmptyStateWidget(
                icon: Icons.checklist,
                message: 'Chưa có công việc')
                : ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (_, i) => TaskTile(
                task:     _tasks[i],
                onToggle: (_) async {
                  await _ctrl.toggle(_tasks[i]);
                  _load();
                },
                onDelete: () async {
                  await _ctrl.delete(_tasks[i].id!);
                  _load();
                },
              ),
            ),
          ),
          // Nút Export / Import lớn
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _export,
                    icon: const Icon(Icons.save_alt),
                    label: const Text('Export JSON'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _import,
                    icon: const Icon(Icons.restore),
                    label: const Text('Import JSON'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}