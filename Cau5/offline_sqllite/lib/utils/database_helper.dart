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
    final path = join(await getDatabasesPath(), 'dictionary.db');
    return openDatabase(path, version: 1, onCreate: (db, _) async {
      await db.execute('''
        CREATE TABLE dictionary (
          id      INTEGER PRIMARY KEY AUTOINCREMENT,
          word    TEXT NOT NULL,
          meaning TEXT NOT NULL
        )
      ''');
    });
  }

  Future<void> insertBatch(List<Map<String, dynamic>> rows) async {
    final db    = await database;
    final batch = db.batch();
    for (final r in rows) {
      final row = Map<String, dynamic>.from(r)..remove('id');
      batch.insert('dictionary', row);
    }
    await batch.commit(noResult: true);
  }

  Future<bool> isEmpty() async {
    final r = await (await database)
        .rawQuery('SELECT COUNT(*) AS c FROM dictionary');
    return (r.first['c'] as int) == 0;
  }

  Future<int> count() async {
    final r = await (await database)
        .rawQuery('SELECT COUNT(*) AS c FROM dictionary');
    return r.first['c'] as int;
  }

  Future<List<Map<String, dynamic>>> search(String q) async {
    final db = await database;
    if (q.isEmpty) {
      return db.query('dictionary', orderBy: 'word ASC', limit: 30);
    }
    return db.query(
      'dictionary',
      where: 'word LIKE ?',
      whereArgs: ['%$q%'],
      orderBy: 'word ASC',
    );
  }
}