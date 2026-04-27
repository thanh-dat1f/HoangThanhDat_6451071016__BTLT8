import 'package:flutter/material.dart';
import '../controllers/note_controller..dart';
import '../models/note_model.dart';
import '../widgets/note_card_widget.dart';
import '../widgets/empty_state_widget.dart';
import 'note_form_screen.dart';

class NoteListScreen extends StatefulWidget {
  const NoteListScreen({super.key});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen> {
  final NoteController _controller = NoteController();
  List<Note> _notes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  // Tải danh sách ghi chú từ database
  Future<void> _loadNotes() async {
    setState(() => _isLoading = true);
    try {
      final notes = await _controller.getAllNotes();
      setState(() {
        _notes = notes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Lỗi tải dữ liệu: $e', Colors.red);
    }
  }

  // Chuyển sang màn hình thêm ghi chú
  Future<void> _navigateToAdd() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const NoteFormScreen()),
    );
    // Reload nếu có thay đổi
    if (result == true) _loadNotes();
  }

  // Chuyển sang màn hình chỉnh sửa
  Future<void> _navigateToEdit(Note note) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => NoteFormScreen(note: note)),
    );
    if (result == true) _loadNotes();
  }

  // Xóa ghi chú trực tiếp từ list
  Future<void> _deleteNote(Note note) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Xóa ghi chú "${note.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _controller.deleteNote(note.id!);
      _loadNotes();
      _showSnackBar('Đã xóa "${note.title}"', Colors.red);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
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
        backgroundColor: Colors.amber.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNotes,
            tooltip: 'Làm mới',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
          ? EmptyStateWidget(
        message: 'Chưa có ghi chú nào\nNhấn + để thêm mới',
        icon: Icons.note_add_outlined,
        actionLabel: 'Thêm ghi chú',
        onAction: _navigateToAdd,
      )
          : ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 80),
        itemCount: _notes.length,
        itemBuilder: (ctx, index) {
          final note = _notes[index];
          return NoteCardWidget(
            note: note,
            onTap: () => _navigateToEdit(note),
            onDelete: () => _deleteNote(note),
          );
        },
      ),

      // FAB để thêm ghi chú mới
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAdd,
        backgroundColor: Colors.amber.shade700,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Thêm ghi chú'),
      ),
    );
  }
}