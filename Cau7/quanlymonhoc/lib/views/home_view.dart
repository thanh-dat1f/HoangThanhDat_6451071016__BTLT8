import 'package:flutter/material.dart';
import '../models/student_model.dart';
import '../controllers/student_controller.dart';
import '../controllers/enrollment_controller.dart';
import '../widgets/student_card.dart';
import '../widgets/stat_box.dart';
import '../widgets/empty_state_widget.dart';
import 'enrollment_view.dart';
import 'course_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final StudentController    _sCtr = StudentController();
  final EnrollmentController _eCtr = EnrollmentController();

  List<StudentModel>         _students = [];
  List<Map<String, dynamic>> _stats    = [];
  bool                       _loading  = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final students = await _sCtr.getAll();
    final stats    = await _eCtr.stats();
    setState(() {
      _students = students;
      _stats    = stats;
      _loading  = false;
    });
  }

  int _courseCount(int studentId) {
    final stat = _stats.firstWhere(
      (s) => s['id'] == studentId,
      orElse: () => {'courseCount': 0},
    );
    return (stat['courseCount'] as int?) ?? 0;
  }

  int get _totalEnrollments =>
      _stats.fold(0, (s, e) => s + ((e['courseCount'] as int?) ?? 0));

  Future<void> _addStudent() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm sinh viên'),
        content: TextField(
          controller: ctrl,
          autofocus:  true,
          decoration: const InputDecoration(
            labelText: 'Họ và tên',
            hintText:  'Nhập tên sinh viên...',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Thêm')),
        ],
      ),
    );
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      try {
        await _sCtr.add(ctrl.text);
        _load();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(e.toString())));
        }
      }
    }
  }

  Future<void> _deleteStudent(StudentModel s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title:   const Text('Xác nhận xóa'),
        content: Text('Xóa sinh viên "${s.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _sCtr.delete(s.id!);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎓 Quản Lý Sinh Viên'),
        actions: [
          IconButton(
            icon:    const Icon(Icons.school),
            tooltip: 'Quản lý môn học',
            onPressed: () async {
              await Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CourseView()));
              _load();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Thống kê
                Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 16, horizontal: 12),
                  color: Colors.deepOrange.shade50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      StatBox(
                        label: 'Sinh viên',
                        value: '${_students.length}',
                        icon:  Icons.people,
                        color: Colors.deepOrange,
                      ),
                      StatBox(
                        label: 'Đăng ký',
                        value: '$_totalEnrollments',
                        icon:  Icons.assignment_turned_in,
                        color: Colors.blue,
                      ),
                    ],
                  ),
                ),
                // Danh sách sinh viên
                Expanded(
                  child: _students.isEmpty
                      ? const EmptyStateWidget(
                          icon:    Icons.person_add,
                          message: 'Chưa có sinh viên')
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.builder(
                            itemCount: _students.length,
                            itemBuilder: (_, i) {
                              final s = _students[i];
                              return StudentCard(
                                student:     s,
                                courseCount: _courseCount(s.id!),
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          EnrollmentView(student: s),
                                    ),
                                  );
                                  _load();
                                },
                                onDelete: () => _deleteStudent(s),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addStudent,
        icon:  const Icon(Icons.person_add),
        label: const Text('Thêm sinh viên'),
      ),
    );
  }
}