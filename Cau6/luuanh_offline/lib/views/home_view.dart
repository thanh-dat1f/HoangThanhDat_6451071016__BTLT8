import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/image_model.dart';
import '../controllers/image_controller.dart';
import '../widgets/image_grid_item.dart';
import '../widgets/empty_state_widget.dart';
import 'image_detail_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final ImageController _ctrl   = ImageController();
  final ImagePicker     _picker = ImagePicker();
  List<ImageModel> _images  = [];
  bool             _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final imgs = await _ctrl.getAll();
    setState(() { _images = imgs; _loading = false; });
  }

  Future<void> _pickGallery() async {
    final f = await _picker.pickImage(source: ImageSource.gallery);
    if (f != null) await _askTitleAndSave(f.path);
  }

  Future<void> _takeCamera() async {
    final f = await _picker.pickImage(source: ImageSource.camera);
    if (f != null) await _askTitleAndSave(f.path);
  }

  Future<void> _createDemo() async {
    final titleCtrl =
        TextEditingController(text: 'Demo ${_images.length + 1}');
    final ok = await _dialog(
      title: 'Ảnh demo',
      body:  TextField(
        controller: titleCtrl,
        decoration: const InputDecoration(labelText: 'Tên ảnh'),
      ),
    );
    if (ok == true) {
      await _ctrl.createDemo(titleCtrl.text);
      _load();
    }
  }

  Future<void> _askTitleAndSave(String path) async {
    final titleCtrl =
        TextEditingController(text: 'Ảnh ${_images.length + 1}');
    final ok = await _dialog(
      title: 'Đặt tên ảnh',
      body:  TextField(
        controller: titleCtrl,
        decoration: const InputDecoration(labelText: 'Tên ảnh'),
      ),
    );
    if (ok == true) {
      await _ctrl.saveFromPicker(path, title: titleCtrl.text);
      _load();
    }
  }

  Future<void> _delete(ImageModel img) async {
    final ok = await _dialog(
      title: 'Xác nhận xóa',
      body:  Text('Xóa ảnh "${img.title}"?'),
    );
    if (ok == true) { await _ctrl.delete(img); _load(); }
  }

  Future<bool?> _dialog({required String title, required Widget body}) =>
      showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: body,
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Hủy')),
            ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('OK')),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('🖼️ Gallery (${_images.length} ảnh)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_photo_alternate),
            onPressed: _createDemo,
            tooltip: 'Tạo ảnh demo',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _images.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.photo_library,
                  message: 'Chưa có ảnh nào')
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount:   3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing:  8,
                  ),
                  itemCount: _images.length,
                  itemBuilder: (_, i) => ImageGridItem(
                    image:    _images[i],
                    onDelete: () => _delete(_images[i]),
                    onTap:    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              ImageDetailView(image: _images[i])),
                    ),
                  ),
                ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'cam',
            onPressed: _takeCamera,
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            child: const Icon(Icons.camera_alt),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'gal',
            onPressed: _pickGallery,
            backgroundColor: Colors.indigoAccent,
            foregroundColor: Colors.white,
            child: const Icon(Icons.photo_library),
          ),
        ],
      ),
    );
  }
}