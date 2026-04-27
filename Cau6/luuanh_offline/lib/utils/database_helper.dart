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
    final path = join(await getDatabasesPath(), 'gallery.db');
    return openDatabase(path, version: 1, onCreate: (db, _) async {
      await db.execute('''
        CREATE TABLE images (
          id        INTEGER PRIMARY KEY AUTOINCREMENT,
          path      TEXT    NOT NULL,
          title     TEXT,
          createdAt TEXT
        )
      ''');
    });
  }

  Future<int> insert(Map<String, dynamic> data) async {
    final row = Map<String, dynamic>.from(data)..remove('id');
    return (await database).insert('images', row);
  }

  Future<List<Map<String, dynamic>>> getAll() async =>
      (await database).query('images', orderBy: 'id DESC');

  Future<int> delete(int id) async =>
      (await database).delete('images', where: 'id=?', whereArgs: [id]);
}