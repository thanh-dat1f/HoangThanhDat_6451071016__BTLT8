import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class FileHelper {
  static const _fileName = 'tasks_backup.json';

  static Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  /// Ghi danh sách JSON ra file
  static Future<String> write(List<Map<String, dynamic>> data) async {
    final file = await _file();
    await file.writeAsString(jsonEncode(data));
    return file.path;
  }

  /// Đọc file JSON – trả null nếu không tồn tại
  static Future<List<Map<String, dynamic>>?> read() async {
    final file = await _file();
    if (!await file.exists()) return null;
    final raw  = await file.readAsString();
    final list = jsonDecode(raw) as List;
    return list.cast<Map<String, dynamic>>();
  }
}