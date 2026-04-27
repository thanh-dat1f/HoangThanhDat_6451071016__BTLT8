import '../models/task_model.dart';
import '../utils/database_helper.dart';
import '../utils/file_helper.dart';

class TaskController {
  final _db = DatabaseHelper();

  Future<List<TaskModel>> getAll() async {
    final maps = await _db.getAll();
    return maps.map(TaskModel.fromMap).toList();
  }

  Future<void> add(String title) async {
    if (title.trim().isEmpty) throw Exception('Nhập tên công việc');
    await _db.insert(TaskModel(title: title.trim()).toMap());
  }

  Future<void> toggle(TaskModel task) async {
    await _db.update(task.copyWith(isDone: !task.isDone).toMap());
  }

  Future<void> delete(int id) async => _db.delete(id);

  // Export ra JSON
  Future<String> export() async {
    final tasks = await getAll();
    return FileHelper.write(tasks.map((t) => t.toJson()).toList());
  }

  // Import từ JSON
  Future<int> import() async {
    final data = await FileHelper.read();
    if (data == null) throw Exception('Không tìm thấy file backup');
    await _db.deleteAll();
    for (final j in data) {
      await _db.insert(TaskModel.fromJson(j).toMap());
    }
    return data.length;
  }
}