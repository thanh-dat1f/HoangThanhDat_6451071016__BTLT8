import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../models/category_model.dart';
import '../controllers/note_controller.dart';
import '../controllers/category_controller.dart';

class NoteFormScreen extends StatefulWidget {
  final Note? note; // null = thêm mới, có giá trị = chỉnh sửa

  const NoteFormScreen({super.key, this.note});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _noteCtrl = NoteController();
  final _catCtrl = CategoryController();

  List<Category> _categories = [];
  Category? _selectedCategory;
  bool _isLoading = false;
  bool _isFetchingCategories = true;

  bool get _isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final cats = await _catCtrl.getAllCategories();
    setState(() {
      _categories = cats;
      _isFetchingCategories = false;

      if (_isEditing) {
        // Điền dữ liệu cũ
        _titleCtrl.text = widget.note!.title;
        _contentCtrl.text = widget.note!.content;
        // Tìm category tương ứng
        try {
          _selectedCategory = _categories.firstWhere(
                (c) => c.id == widget.note!.categoryId,
          );
        } catch (_) {
          _selectedCategory = _categories.isNotEmpty ? _categories.first : null;
        }
      } else {
        // Mặc định chọn category đầu tiên
        _selectedCategory = _categories.isNotEmpty ? _categories.first : null;
      }
    });
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn danh mục')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (_isEditing) {
        await _noteCtrl.updateNote(
          id: widget.note!.id!,
          title: _titleCtrl.text,
          content: _contentCtrl.text,
          categoryId: _selectedCategory!.id!,
        );
      } else {
        await _noteCtrl.addNote(
          title: _titleCtrl.text,
          content: _contentCtrl.text,
          categoryId: _selectedCategory!.id!,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc muốn xóa ghi chú này?'),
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
      await _noteCtrl.deleteNote(widget.note!.id!);
      if (mounted) Navigator.pop(context, true);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Chỉnh Sửa Ghi Chú' : 'Thêm Ghi Chú'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _handleDelete,
            ),
        ],
      ),
      body: _isFetchingCategories
          ? const Center(child: CircularProgressIndicator())
          : _categories.isEmpty
          ? const Center(
        child: Text(
          'Chưa có danh mục!\nVui lòng tạo danh mục trước.',
          textAlign: TextAlign.center,
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Dropdown chọn danh mục
              DropdownButtonFormField<Category>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Danh mục',
                  prefixIcon: const Icon(Icons.folder_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: _categories
                    .map(
                      (cat) => DropdownMenuItem(
                    value: cat,
                    child: Text(cat.name),
                  ),
                )
                    .toList(),
                onChanged: (val) =>
                    setState(() => _selectedCategory = val),
                validator: (val) =>
                val == null ? 'Vui lòng chọn danh mục' : null,
              ),
              const SizedBox(height: 14),

              // Tiêu đề
              TextFormField(
                controller: _titleCtrl,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Nhập tiêu đề'
                    : null,
                decoration: InputDecoration(
                  labelText: 'Tiêu đề',
                  prefixIcon: const Icon(Icons.title),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),

              // Nội dung
              TextFormField(
                controller: _contentCtrl,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Nhập nội dung'
                    : null,
                maxLines: 7,
                decoration: InputDecoration(
                  labelText: 'Nội dung',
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
                label: Text(_isEditing ? 'Cập nhật' : 'Lưu'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.teal,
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