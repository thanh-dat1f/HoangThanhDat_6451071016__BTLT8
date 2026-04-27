import '../models/category_model.dart';
import '../utils/database_helper.dart';

class CategoryController {
  final DatabaseHelper _db = DatabaseHelper();

  Future<List<Category>> getAllCategories() async {
    return await _db.getAllCategories();
  }

  Future<int> addCategory(String name) async {
    if (name.trim().isEmpty) {
      throw Exception('Tên danh mục không được để trống');
    }
    final category = Category(name: name.trim());
    return await _db.insertCategory(category);
  }

  Future<int> deleteCategory(int id) async {
    return await _db.deleteCategory(id);
  }
}