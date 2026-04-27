import '../models/image_model.dart';
import '../utils/database_helper.dart';
import '../utils/file_helper.dart';

class ImageController {
  final _db = DatabaseHelper();

  Future<List<ImageModel>> getAll() async {
    final maps = await _db.getAll();
    return maps.map(ImageModel.fromMap).toList();
  }

  /// Lưu ảnh thật từ image_picker
  Future<void> saveFromPicker(String sourcePath, {String? title}) async {
    final savedPath = await FileHelper.saveImage(sourcePath);
    final img = ImageModel(
      path:      savedPath,
      title:     title,
      createdAt: DateTime.now().toIso8601String(),
    );
    await _db.insert(img.toMap());
  }

  /// Tạo ảnh demo (giả lập)
  Future<void> createDemo(String title) async {
    final path = await FileHelper.createPlaceholder(title);
    final img  = ImageModel(
      path:      path,
      title:     title,
      createdAt: DateTime.now().toIso8601String(),
    );
    await _db.insert(img.toMap());
  }

  Future<void> delete(ImageModel img) async {
    await FileHelper.deleteFile(img.path);
    await _db.delete(img.id!);
  }
}