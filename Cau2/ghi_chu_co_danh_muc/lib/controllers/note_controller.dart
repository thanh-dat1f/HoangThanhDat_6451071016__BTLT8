import '../models/note_model.dart';
import '../utils/database_helper.dart';

class NoteController {
  final DatabaseHelper _db = DatabaseHelper();

  // Lấy tất cả ghi chú (có join categoryName)
  Future<List<Note>> getAllNotes() async {
    return await _db.getAllNotes();
  }

  // Lấy ghi chú theo danh mục
  Future<List<Note>> getNotesByCategory(int categoryId) async {
    return await _db.getNotesByCategory(categoryId);
  }

  // Thêm ghi chú
  Future<int> addNote({
    required String title,
    required String content,
    required int categoryId,
  }) async {
    _validate(title, content);
    final note = Note(
      title: title.trim(),
      content: content.trim(),
      categoryId: categoryId,
    );
    return await _db.insertNote(note);
  }

  // Cập nhật ghi chú
  Future<int> updateNote({
    required int id,
    required String title,
    required String content,
    required int categoryId,
  }) async {
    _validate(title, content);
    final note = Note(
      id: id,
      title: title.trim(),
      content: content.trim(),
      categoryId: categoryId,
    );
    return await _db.updateNote(note);
  }

  // Xóa ghi chú
  Future<int> deleteNote(int id) async {
    return await _db.deleteNote(id);
  }

  void _validate(String title, String content) {
    if (title.trim().isEmpty) throw Exception('Tiêu đề không được trống');
    if (content.trim().isEmpty) throw Exception('Nội dung không được trống');
  }
}