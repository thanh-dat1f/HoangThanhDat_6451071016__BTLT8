import 'package:flutter/material.dart';
import '../models/student_model.dart';
import '../controllers/enrollment_controller.dart';

class EnrollmentView extends StatefulWidget {
  final StudentModel student;
  const EnrollmentView({super.key, required this.student});
  @override
  State<EnrollmentView> createState() => _EnrollmentViewState();
}

class _EnrollmentViewState extends State<EnrollmentView> {
  final EnrollmentController _ctrl = EnrollmentController();
  List<Map<String, dynamic>> _courses = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await _ctrl.coursesWithStatus(widget.student.id!);
    setState(() { _courses = list; _loading = false; });
  }

  Future<void> _toggle(Map<String, dynamic> course) async {
    final enrolled = course['enrollId'] != null;
    await _ctrl.toggle(widget.student.id!, course['id'], enrolled);
    _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(enrolled
            ? '❌ Hủy đăng ký ${course['name']}'
            : '✅ Đã đăng ký ${course['name']}'),
        backgroundColor: enrolled ? Colors.orange : Colors.green,
        duration: const Duration(seconds: 1),
      ));
    }
  }

  int get _enrolledCount =>
      _courses.where((c) => c['enrollId'] != null).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text('Môn học – ${widget.student.name}')),
      body: Column(
        children: [
          // Header SV
          Container(
            width:   double.infinity,
            padding: const EdgeInsets.all(16),
            color:   Colors.deepOrange.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.student.name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                Text(
                  'Đã đăng ký: $_enrolledCount / ${_courses.length} môn',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          // Hướng dẫn
          Padding(
            padding: const EdgeInsets.symmetric(
                vertical: 10, horizontal: 16),
            child: Text(
              'Tích vào môn để đăng ký – bỏ tích để hủy',
              style: TextStyle(
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                  fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),
          // Danh sách môn
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _courses.length,
                    itemBuilder: (_, i) {
                      final c       = _courses[i];
                      final enrolled = c['enrollId'] != null;
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        child: CheckboxListTile(
                          value:       enrolled,
                          onChanged:   (_) => _toggle(c),
                          activeColor: Colors.deepOrange,
                          title: Text(
                            c['name'],
                            style: TextStyle(
                              fontWeight: enrolled
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: enrolled
                                  ? Colors.deepOrange
                                  : Colors.black87,
                            ),
                          ),
                          subtitle: Text(
                            enrolled ? '✓ Đã đăng ký' : 'Chưa đăng ký',
                            style: TextStyle(
                              color: enrolled ? Colors.green : Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          secondary: Icon(
                            enrolled
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: enrolled ? Colors.green : Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}