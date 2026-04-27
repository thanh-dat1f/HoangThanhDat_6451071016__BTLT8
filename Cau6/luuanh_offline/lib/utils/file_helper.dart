import 'dart:io';
import 'package:path_provider/path_provider.dart';

class FileHelper {
  static Future<Directory> _imgDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir  = Directory('${base.path}/gallery');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Copy ảnh thực từ source vào thư mục app
  static Future<String> saveImage(String sourcePath) async {
    final dir  = await _imgDir();
    final name = 'img_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final dest = File('${dir.path}/$name');
    await File(sourcePath).copy(dest.path);
    return dest.path;
  }

  /// Tạo file giả lập để demo (không cần camera/gallery thật)
  static Future<String> createPlaceholder(String label) async {
    final dir  = await _imgDir();
    final name = 'placeholder_${DateTime.now().millisecondsSinceEpoch}.txt';
    final file = File('${dir.path}/$name');
    await file.writeAsString('PLACEHOLDER:$label');
    return file.path;
  }

  static Future<void> deleteFile(String path) async {
    final f = File(path);
    if (await f.exists()) await f.delete();
  }

  static Future<bool> exists(String path) => File(path).exists();
}