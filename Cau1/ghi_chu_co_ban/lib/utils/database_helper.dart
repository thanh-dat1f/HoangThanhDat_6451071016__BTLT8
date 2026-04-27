import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note_model.dart';

class DatabaseHelper {
  // Singleton pattern
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  // Tên database và table
  static const String _dbName = 'notes.db';
  static const int _dbVersion = 1;
  static const String _tableName = 'notes';

  // Lấy instance của database (tạo nếu chưa có)
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  // Khởi tạo database
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createTable,
    );
  }

  // Tạo bảng notes
  Future<void> _createTable(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id      INTEGER PRIMARY KEY AUTOINCREMENT,
        title   TEXT NOT NULL,
        content TEXT NOT NULL
      )
    ''');
  }

  // ============ CRUD Operations ============

  // INSERT - Thêm ghi chú mới
  Future<int> insertNote(Note note) async {
    final db = await database;
    return await db.insert(
      _tableName,
      note.toMap()..remove('id'), // Bỏ id để auto-increment
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // SELECT ALL - Lấy tất cả ghi chú
  Future<List<Note>> getAllNotes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      orderBy: 'id DESC', // Mới nhất lên trên
    );
    return maps.map((map) => Note.fromMap(map)).toList();
  }

  // SELECT ONE - Lấy một ghi chú theo id
  Future<Note?> getNoteById(int id) async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Note.fromMap(maps.first);
  }

  // UPDATE - Cập nhật ghi chú
  Future<int> updateNote(Note note) async {
    final db = await database;
    return await db.update(
      _tableName,
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  // DELETE - Xóa ghi chú
  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Đóng database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}