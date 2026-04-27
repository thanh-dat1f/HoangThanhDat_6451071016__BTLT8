import '../models/note_model.dart';
import '../utils/database_helper.dart';

class NoteController {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Lấy danh sách tất cả ghi chú
  Future<List<Note>> getAllNotes() async {
    return await _dbHelper.getAllNotes();
  }

  // Thêm ghi chú mới
  Future<int> addNote({
    required String title,
    required String content,
  }) async {
    _validateInput(title, content);
    final note = Note(title: title.trim(), content: content.trim());
    return await _dbHelper.insertNote(note);
  }

  // Cập nhật ghi chú
  Future<int> updateNote({
    required int id,
    required String title,
    required String content,
  }) async {
    _validateInput(title, content);
    final note = Note(id: id, title: title.trim(), content: content.trim());
    return await _dbHelper.updateNote(note);
  }

  // Xóa ghi chú
  Future<int> deleteNote(int id) async {
    return await _dbHelper.deleteNote(id);
  }

  // Validate đầu vào
  void _validateInput(String title, String content) {
    if (title.trim().isEmpty) {
      throw Exception('Tiêu đề không được để trống');
    }
    if (content.trim().isEmpty) {
      throw Exception('Nội dung không được để trống');
    }
  }
}