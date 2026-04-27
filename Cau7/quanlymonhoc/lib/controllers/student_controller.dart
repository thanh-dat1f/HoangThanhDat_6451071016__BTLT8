import '../models/student_model.dart';
import '../utils/database_helper.dart';

class StudentController {
  final _db = DatabaseHelper();

  Future<List<StudentModel>> getAll() async {
    final maps = await _db.getStudents();
    return maps.map(StudentModel.fromMap).toList();
  }

  Future<void> add(String name) async {
    if (name.trim().isEmpty) throw Exception('Tên không được trống');
    await _db.insertStudent(name.trim());
  }

  Future<void> delete(int id) async => _db.deleteStudent(id);
}