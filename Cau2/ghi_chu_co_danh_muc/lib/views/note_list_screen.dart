import 'package:flutter/material.dart';
import '../controllers/note_controller.dart';
import '../controllers/category_controller.dart';
import '../models/note_model.dart';
import '../models/category_model.dart';
import '../widgets/note_card_widget.dart';
import '../widgets/category_chip_widget.dart';
import '../widgets/empty_state_widget.dart';
import 'note_form_screen.dart';
import 'category_manage_screen.dart';

class NoteListScreen extends StatefulWidget {
  const NoteListScreen({super.key});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen> {
  final NoteController _noteCtrl = NoteController();
  final CategoryController _catCtrl = CategoryController();

  List<Note> _notes = [];
  List<Category> _categories = [];
  int? _selectedCategoryId; // null = hiển thị tất cả
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _isLoading = true);
    try {
      final notes = _selectedCategoryId == null
          ? await _noteCtrl.getAllNotes()
          : await _noteCtrl.getNotesByCategory(_selectedCategoryId!);
      final cats = await _catCtrl.getAllCategories();
      setState(() {
        _notes = notes;
        _categories = cats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // Khi chọn filter category
  void _onCategoryFilter(int? categoryId) {
    setState(() => _selectedCategoryId = categoryId);
    _loadAll();
  }

  Future<void> _navigateToAdd() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const NoteFormScreen()),
    );
    if (result == true) _loadAll();
  }

  Future<void> _navigateToEdit(Note note) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => NoteFormScreen(note: note)),
    );
    if (result == true) _loadAll();
  }

  Future<void> _navigateToCategories() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CategoryManageScreen()),
    );
    _loadAll(); // Reload sau khi quản lý category
  }

  Future<void> _deleteNote(Note note) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Xóa ghi chú "${note.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Hủy')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Xóa', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await _noteCtrl.deleteNote(note.id!);
      _loadAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã xóa "${note.title}"'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(
          'Ghi Chú (${_notes.length})',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          // Nút quản lý danh mục
          IconButton(
            icon: const Icon(Icons.category_outlined),
            onPressed: _navigateToCategories,
            tooltip: 'Quản lý danh mục',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAll,
            tooltip: 'Làm mới',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips theo category
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: CategoryChipWidget(
              categories: _categories,
              selectedId: _selectedCategoryId,
              onSelected: _onCategoryFilter,
            ),
          ),
          const Divider(height: 1),

          // Danh sách ghi chú
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _notes.isEmpty
                ? EmptyStateWidget(
              message: _selectedCategoryId == null
                  ? 'Chưa có ghi chú nào\nNhấn + để thêm mới'
                  : 'Không có ghi chú trong danh mục này',
            )
                : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: _notes.length,
              itemBuilder: (ctx, i) {
                final note = _notes[i];
                return NoteCardWidget(
                  note: note,
                  onTap: () => _navigateToEdit(note),
                  onDelete: () => _deleteNote(note),
                );
              },
            ),
          ),
        ],
      ),

      // FAB thêm ghi chú mới
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAdd,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Thêm ghi chú'),
      ),
    );
  }
}