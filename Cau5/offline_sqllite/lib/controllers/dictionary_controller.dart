import '../models/word_model.dart';
import '../utils/database_helper.dart';
import '../utils/json_loader.dart';

class DictionaryController {
  final _db = DatabaseHelper();

  /// Gọi lần đầu khởi động app – nạp JSON vào DB nếu còn trống
  Future<void> initialize() async {
    if (await _db.isEmpty()) {
      final data  = await JsonLoader.loadDictionary();
      final words = data.map(WordModel.fromJson).toList();
      await _db.insertBatch(words.map((w) => w.toMap()).toList());
    }
  }

  Future<List<WordModel>> search(String query) async {
    final maps = await _db.search(query);
    return maps.map(WordModel.fromMap).toList();
  }

  Future<int> totalCount() => _db.count();
}