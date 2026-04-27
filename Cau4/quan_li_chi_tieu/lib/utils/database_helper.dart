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
    final path = join(await getDatabasesPath(), 'expense.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int _) async {
    await db.execute('''
      CREATE TABLE categories (
        id   INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE expenses (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        amount     REAL    NOT NULL,
        note       TEXT    NOT NULL,
        categoryId INTEGER NOT NULL,
        FOREIGN KEY (categoryId) REFERENCES categories(id)
      )
    ''');
    for (final n in ['Ăn uống', 'Di chuyển', 'Mua sắm', 'Giải trí', 'Y tế']) {
      await db.insert('categories', {'name': n});
    }
  }

  // ── Categories ──────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getCategories() async =>
      (await database).query('categories');

  Future<int> insertCategory(String name) async =>
      (await database).insert('categories', {'name': name});

  // ── Expenses ────────────────────────────────────────────────
  Future<int> insertExpense(Map<String, dynamic> data) async {
    final row = Map<String, dynamic>.from(data)..remove('id');
    return (await database).insert('expenses', row);
  }

  Future<List<Map<String, dynamic>>> getAllExpenses() async =>
      (await database).rawQuery('''
        SELECT expenses.*, categories.name AS categoryName
        FROM expenses
        JOIN categories ON expenses.categoryId = categories.id
        ORDER BY expenses.id DESC
      ''');

  Future<int> updateExpense(Map<String, dynamic> data) async =>
      (await database)
          .update('expenses', data, where: 'id=?', whereArgs: [data['id']]);

  Future<int> deleteExpense(int id) async =>
      (await database).delete('expenses', where: 'id=?', whereArgs: [id]);

  // Tổng theo category
  Future<List<Map<String, dynamic>>> totalByCategory() async =>
      (await database).rawQuery('''
        SELECT categories.name, SUM(expenses.amount) AS total
        FROM expenses
        JOIN categories ON expenses.categoryId = categories.id
        GROUP BY categories.id
        ORDER BY total DESC
      ''');
}