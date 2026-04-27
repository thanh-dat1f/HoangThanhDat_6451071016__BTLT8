import 'package:flutter/material.dart';
import '../models/word_model.dart';
import '../controllers/dictionary_controller.dart';
import '../widgets/word_tile.dart';
import '../widgets/search_bar_widget.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final DictionaryController _ctrl      = DictionaryController();
  final TextEditingController _searchCtrl = TextEditingController();

  List<WordModel> _words     = [];
  bool            _loading   = true;
  int             _total     = 0;
  String          _query     = '';

  @override
  void initState() { super.initState(); _init(); }

  Future<void> _init() async {
    await _ctrl.initialize();
    _total = await _ctrl.totalCount();
    await _search('');
    setState(() => _loading = false);
  }

  Future<void> _search(String q) async {
    setState(() => _query = q);
    final words = await _ctrl.search(q);
    setState(() => _words = words);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('📖 Từ Điển Offline')),
      body: Column(
        children: [
          // Thông tin
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.teal.shade50,
            child: Text(
              'Database: $_total từ  •  Kết quả: ${_words.length}',
              style: TextStyle(
                  color: Colors.teal.shade800,
                  fontWeight: FontWeight.w600),
            ),
          ),
          // Tìm kiếm
          SearchBarWidget(
            controller: _searchCtrl,
            onChanged:  _search,
          ),
          // Danh sách
          Expanded(
            child: _loading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Đang tải từ điển...'),
                      ],
                    ),
                  )
                : _words.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off,
                                size: 60, color: Colors.grey.shade300),
                            const SizedBox(height: 12),
                            Text(
                              'Không tìm thấy "$_query"',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _words.length,
                        itemBuilder: (_, i) =>
                            WordTile(word: _words[i]),
                      ),
          ),
        ],
      ),
    );
  }
}