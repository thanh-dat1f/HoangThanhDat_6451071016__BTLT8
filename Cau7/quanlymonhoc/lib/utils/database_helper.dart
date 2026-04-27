import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _i = DatabaseHelper._();
  factory DatabaseHelper() => _i;
  DatabaseHelper._();
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'student.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int _) async {
    await db.execute('''
      CREATE TABLE students (
        id   INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE courses (
        id   INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE enrollments (
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        studentId INTEGER NOT NULL,
        courseId  INTEGER NOT NULL,
        FOREIGN KEY (studentId) REFERENCES students(id) ON DELETE CASCADE,
        FOREIGN KEY (courseId)  REFERENCES courses(id)  ON DELETE CASCADE,
        UNIQUE (studentId, courseId)
      )
    ''');
    // Mẫu
    for (final n in ['Nguyễn Văn An', 'Trần Thị Bình', 'Lê Văn Cường']) {
      await db.insert('students', {'name': n});
    }
    for (final n in ['Lập trình Mobile', 'Cơ sở dữ liệu', 'Mạng máy tính', 'Trí tuệ nhân tạo']) {
      await db.insert('courses', {'name': n});
    }
  }

  // ── Students ────────────────────────────────────────────────
  Future<int> insertStudent(String name) async =>
      (await database).insert('students', {'name': name});

  Future<List<Map<String, dynamic>>> getStudents() async =>
      (await database).query('students', orderBy: 'name ASC');

  Future<int> deleteStudent(int id) async =>
      (await database).delete('students', where: 'id=?', whereArgs: [id]);

  // ── Courses ─────────────────────────────────────────────────
  Future<int> insertCourse(String name) async =>
      (await database).insert('courses', {'name': name});

  Future<List<Map<String, dynamic>>> getCourses() async =>
      (await database).query('courses', orderBy: 'name ASC');

  Future<int> deleteCourse(int id) async =>
      (await database).delete('courses', where: 'id=?', whereArgs: [id]);

  // ── Enrollments ─────────────────────────────────────────────
  Future<int> enroll(int studentId, int courseId) async {
    try {
      return (await database).insert('enrollments',
          {'studentId': studentId, 'courseId': courseId});
    } catch (_) {
      return -1; // đã đăng ký
    }
  }

  Future<int> unenroll(int studentId, int courseId) async =>
      (await database).delete('enrollments',
          where: 'studentId=? AND courseId=?',
          whereArgs: [studentId, courseId]);

  /// Tất cả môn + cột enrollId (null nếu chưa đăng ký)
  Future<List<Map<String, dynamic>>> coursesWithStatus(int studentId) async =>
      (await database).rawQuery('''
        SELECT courses.id, courses.name, enrollments.id AS enrollId
        FROM courses
        LEFT JOIN enrollments
          ON courses.id = enrollments.courseId
         AND enrollments.studentId = ?
        ORDER BY courses.name ASC
      ''', [studentId]);

  /// Sinh viên của một môn
  Future<List<Map<String, dynamic>>> studentsByCourse(int courseId) async =>
      (await database).rawQuery('''
        SELECT students.*
        FROM students
        JOIN enrollments ON students.id = enrollments.studentId
        WHERE enrollments.courseId = ?
        ORDER BY students.name
      ''', [courseId]);

  /// Thống kê số môn mỗi sinh viên
  Future<List<Map<String, dynamic>>> enrollStats() async =>
      (await database).rawQuery('''
        SELECT students.id, students.name,
               COUNT(enrollments.courseId) AS courseCount
        FROM students
        LEFT JOIN enrollments ON students.id = enrollments.studentId
        GROUP BY students.id
        ORDER BY students.name
      ''');
}