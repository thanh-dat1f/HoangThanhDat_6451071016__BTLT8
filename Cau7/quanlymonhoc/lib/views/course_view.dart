import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../controllers/course_controller.dart';
import '../controllers/enrollment_controller.dart';

class CourseView extends StatefulWidget {
  const CourseView({super.key});
  @override
  State<CourseView> createState() => _CourseViewState();
}

class _CourseViewState extends State<CourseView> {
  final CourseController     _ctrl       = CourseController();
  final EnrollmentController _enrollCtrl = EnrollmentController();
  final _nameCtrl = TextEditingController();
  List<CourseModel> _courses = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final list = await _ctrl.getAll();
    setState(() => _courses = list);
  }

  Future<void> _add() async {
    try {
      await _ctrl.add(_nameCtrl.text);
      _nameCtrl.clear();
      _load();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _showStudents(CourseModel course) async {
    final students = await _enrollCtrl.studentsByCourse(course.id!);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('SV – ${course.name}'),
        content: SizedBox(
          width:  double.maxFinite,
          child: students.isEmpty
              ? const Text('Chưa có sinh viên đăng ký')
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: students.length,
                  itemBuilder: (_, i) => ListTile(
                    leading: CircleAvatar(child: Text('${i + 1}')),
                    title:   Text(students[i]['name']),
                  ),
                ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Đóng')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý môn học')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Tên môn học',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _add,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 15),
                  ),
                  child: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _courses.length,
              itemBuilder: (_, i) {
                final c = _courses[i];
                return ListTile(
                  leading: const Icon(Icons.school,
                      color: Colors.deepOrange),
                  title:    Text(c.name),
                  subtitle: const Text('Nhấn để xem SV đã đăng ký'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      await _ctrl.delete(c.id!);
                      _load();
                    },
                  ),
                  onTap: () => _showStudents(c),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}