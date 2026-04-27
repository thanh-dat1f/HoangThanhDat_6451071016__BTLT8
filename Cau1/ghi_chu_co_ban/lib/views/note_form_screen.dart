import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../controllers/note_controller..dart';

class NoteFormScreen extends StatefulWidget {
  // Nếu note != null → chế độ chỉnh sửa, nếu null → chế độ thêm mới
  final Note? note;

  const NoteFormScreen({super.key, this.note});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _controller = NoteController();

  bool _isLoading = false;
  bool get _isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    // Nếu đang edit thì điền dữ liệu cũ vào form
    if (_isEditing) {
      _titleCtrl.text = widget.note!.title;
      _contentCtrl.text = widget.note!.content;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  // Xử lý lưu (thêm hoặc cập nhật)
  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (_isEditing) {
        // Cập nhật ghi chú
        await _controller.updateNote(
          id: widget.note!.id!,
          title: _titleCtrl.text,
          content: _contentCtrl.text,
        );
        _showSnackBar('Đã cập nhật ghi chú!', Colors.green);
      } else {
        // Thêm ghi chú mới
        await _controller.addNote(
          title: _titleCtrl.text,
          content: _contentCtrl.text,
        );
        _showSnackBar('Đã thêm ghi chú mới!', Colors.blue);
      }

      if (mounted) Navigator.pop(context, true); // Trả về true để reload list
    } catch (e) {
      _showSnackBar('Lỗi: ${e.toString()}', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Xử lý xóa
  Future<void> _handleDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc muốn xóa ghi chú này không?'),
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
      await _controller.deleteNote(widget.note!.id!);
      _showSnackBar('Đã xóa ghi chú!', Colors.red);
      if (mounted) Navigator.pop(context, true);
    }
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Chỉnh Sửa Ghi Chú' : 'Thêm Ghi Chú Mới'),
        backgroundColor: Colors.amber.shade700,
        foregroundColor: Colors.white,
        actions: [
          // Nút xóa chỉ hiển thị khi đang chỉnh sửa
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _handleDelete,
              tooltip: 'Xóa ghi chú',
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Field: Tiêu đề
              TextFormField(
                controller: _titleCtrl,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập tiêu đề';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Tiêu đề',
                  hintText: 'Nhập tiêu đề ghi chú...',
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),

              // Field: Nội dung
              TextFormField(
                controller: _contentCtrl,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập nội dung';
                  }
                  return null;
                },
                maxLines: 8,
                decoration: InputDecoration(
                  labelText: 'Nội dung',
                  hintText: 'Nhập nội dung ghi chú...',
                  prefixIcon: const Icon(Icons.notes),
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Nút Lưu
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _handleSave,
                icon: _isLoading
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.save),
                label: Text(_isLoading
                    ? 'Đang lưu...'
                    : (_isEditing ? 'Cập nhật' : 'Lưu ghi chú')),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.amber.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}