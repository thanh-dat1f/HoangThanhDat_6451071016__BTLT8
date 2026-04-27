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
    final path = join(await getDatabasesPath(), 'todo.db');
    return openDatabase(path, version: 1, onCreate: (db, _) async {
      await db.execute('''
        CREATE TABLE tasks (
          id     INTEGER PRIMARY KEY AUTOINCREMENT,
          title  TEXT    NOT NULL,
          isDone INTEGER NOT NULL DEFAULT 0
        )
      ''');
    });
  }

  Future<int> insert(Map<String, dynamic> data) async {
    final row = Map<String, dynamic>.from(data)..remove('id');
    return (await database).insert('tasks', row);
  }

  Future<List<Map<String, dynamic>>> getAll() async =>
      (await database).query('tasks', orderBy: 'id ASC');

  Future<int> update(Map<String, dynamic> data) async =>
      (await database)
          .update('tasks', data, where: 'id=?', whereArgs: [data['id']]);

  Future<int> delete(int id) async =>
      (await database).delete('tasks', where: 'id=?', whereArgs: [id]);

  Future<void> deleteAll() async =>
      (await database).delete('tasks');
}