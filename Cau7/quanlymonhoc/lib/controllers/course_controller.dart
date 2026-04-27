import '../models/course_model.dart';
import '../utils/database_helper.dart';

class CourseController {
  final _db = DatabaseHelper();

  Future<List<CourseModel>> getAll() async {
    final maps = await _db.getCourses();
    return maps.map(CourseModel.fromMap).toList();
  }

  Future<void> add(String name) async {
    if (name.trim().isEmpty) throw Exception('Tên môn không được trống');
    await _db.insertCourse(name.trim());
  }

  Future<void> delete(int id) async => _db.deleteCourse(id);
}