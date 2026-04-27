import '../utils/database_helper.dart';

class EnrollmentController {
  final _db = DatabaseHelper();

  /// Danh sách môn + trạng thái đăng ký của sinh viên
  Future<List<Map<String, dynamic>>> coursesWithStatus(int studentId) =>
      _db.coursesWithStatus(studentId);

  /// Đăng ký / hủy đăng ký
  Future<void> toggle(int studentId, int courseId, bool enrolled) async {
    if (enrolled) {
      await _db.unenroll(studentId, courseId);
    } else {
      await _db.enroll(studentId, courseId);
    }
  }

  Future<List<Map<String, dynamic>>> studentsByCourse(int courseId) =>
      _db.studentsByCourse(courseId);

  Future<List<Map<String, dynamic>>> stats() => _db.enrollStats();
}