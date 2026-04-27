import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category_model.dart';
import '../models/note_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  static const String _dbName = 'notes_category.db';
  static const int _dbVersion = 1;

  // Tên các bảng
  static const String _categoriesTable = 'categories';
  static const String _notesTable = 'notes';

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createTables,
    );
  }

  // Tạo các bảng với khóa ngoại
  Future<void> _createTables(Database db, int version) async {
    // Bảng categories
    await db.execute('''
      CREATE TABLE $_categoriesTable (
        id   INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    // Bảng notes với khóa ngoại tham chiếu categories
    await db.execute('''
      CREATE TABLE $_notesTable (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        title      TEXT NOT NULL,
        content    TEXT NOT NULL,
        categoryId INTEGER NOT NULL,
        FOREIGN KEY (categoryId) REFERENCES $_categoriesTable(id)
          ON DELETE CASCADE
      )
    ''');

    // Chèn một số danh mục mẫu
    await db.insert(_categoriesTable, {'name': 'Cá nhân'});
    await db.insert(_categoriesTable, {'name': 'Công việc'});
    await db.insert(_categoriesTable, {'name': 'Học tập'});
    await db.insert(_categoriesTable, {'name': 'Ý tưởng'});
  }

  // ==================== CATEGORY CRUD ====================

  Future<int> insertCategory(Category category) async {
    final db = await database;
    return await db.insert(
      _categoriesTable,
      {'name': category.name},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<Category>> getAllCategories() async {
    final db = await database;
    final maps = await db.query(_categoriesTable, orderBy: 'name ASC');
    return maps.map((m) => Category.fromMap(m)).toList();
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return await db.delete(
      _categoriesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== NOTE CRUD ====================

  // Thêm ghi chú mới
  Future<int> insertNote(Note note) async {
    final db = await database;
    final map = note.toMap()..remove('id');
    return await db.insert(_notesTable, map);
  }

  // Lấy tất cả ghi chú (JOIN với categories để lấy tên category)
  Future<List<Note>> getAllNotes() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT 
        n.id, 
        n.title, 
        n.content, 
        n.categoryId,
        c.name AS categoryName
      FROM $_notesTable n
      INNER JOIN $_categoriesTable c ON n.categoryId = c.id
      ORDER BY n.id DESC
    ''');
    return maps.map((m) => Note.fromMap(m)).toList();
  }

  // Lọc ghi chú theo danh mục
  Future<List<Note>> getNotesByCategory(int categoryId) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT 
        n.id, 
        n.title, 
        n.content, 
        n.categoryId,
        c.name AS categoryName
      FROM $_notesTable n
      INNER JOIN $_categoriesTable c ON n.categoryId = c.id
      WHERE n.categoryId = ?
      ORDER BY n.id DESC
    ''', [categoryId]);
    return maps.map((m) => Note.fromMap(m)).toList();
  }

  // Cập nhật ghi chú
  Future<int> updateNote(Note note) async {
    final db = await database;
    return await db.update(
      _notesTable,
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  // Xóa ghi chú
  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete(
      _notesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}