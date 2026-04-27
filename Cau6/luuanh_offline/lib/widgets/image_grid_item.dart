import 'dart:io';
import 'package:flutter/material.dart';
import '../models/image_model.dart';

class ImageGridItem extends StatelessWidget {
  final ImageModel   image;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ImageGridItem({
    super.key,
    required this.image,
    required this.onTap,
    required this.onDelete,
  });

  // Màu placeholder theo id
  Color get _color {
    const colors = [
      Colors.red, Colors.blue, Colors.green,
      Colors.orange, Colors.purple, Colors.teal,
    ];
    return colors[(image.id ?? 0) % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          // Ảnh hoặc placeholder
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: FutureBuilder<bool>(
              future: File(image.path).exists(),
              builder: (_, snap) {
                if (snap.data == true) {
                  return Image.file(
                    File(image.path),
                    fit:          BoxFit.cover,
                    width:        double.infinity,
                    height:       double.infinity,
                    errorBuilder: (_, __, ___) => _placeholder(),
                  );
                }
                return _placeholder();
              },
            ),
          ),
          // Label dưới
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end:   Alignment.topCenter,
                  colors: [Colors.black54, Colors.transparent],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft:  Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              padding: const EdgeInsets.all(6),
              child: Text(
                image.title ?? '#${image.id}',
                style: const TextStyle(
                    color: Colors.white, fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          // Nút xóa
          Positioned(
            top: 4, right: 4,
            child: GestureDetector(
              onTap: onDelete,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                    color: Colors.red, shape: BoxShape.circle),
                child: const Icon(Icons.close,
                    color: Colors.white, size: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
        color: _color.withOpacity(.3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image, color: _color, size: 36),
            const SizedBox(height: 4),
            Text(
              image.title ?? 'IMG',
              style: const TextStyle(fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
}