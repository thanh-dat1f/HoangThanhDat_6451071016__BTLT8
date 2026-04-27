import '../models/category_model.dart';
import '../models/expense_model.dart';
import '../utils/database_helper.dart';

class ExpenseController {
  final _db = DatabaseHelper();

  Future<List<CategoryModel>> getCategories() async {
    final maps = await _db.getCategories();
    return maps.map(CategoryModel.fromMap).toList();
  }

  Future<List<ExpenseModel>> getAll() async {
    final maps = await _db.getAllExpenses();
    return maps.map(ExpenseModel.fromMap).toList();
  }

  Future<void> add(double amount, String note, int categoryId) async {
    if (amount <= 0)          throw Exception('Số tiền phải > 0');
    if (note.trim().isEmpty)  throw Exception('Nhập ghi chú');
    final e = ExpenseModel(amount: amount, note: note.trim(), categoryId: categoryId);
    await _db.insertExpense(e.toMap());
  }

  Future<void> update(ExpenseModel e) async => _db.updateExpense(e.toMap());

  Future<void> delete(int id) async => _db.deleteExpense(id);

  Future<double> totalAmount() async {
    final list = await getAll();
    return list.fold<double>(0.0, (s, e) => s + e.amount);
  }

  Future<List<Map<String, dynamic>>> totalByCategory() async =>
      _db.totalByCategory();
}