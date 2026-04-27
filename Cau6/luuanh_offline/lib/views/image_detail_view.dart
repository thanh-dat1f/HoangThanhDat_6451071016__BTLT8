import 'dart:io';
import 'package:flutter/material.dart';
import '../models/image_model.dart';

class ImageDetailView extends StatelessWidget {
  final ImageModel image;
  const ImageDetailView({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(image.title ?? 'Chi tiết ảnh'),
      ),
      body: Center(
        child: FutureBuilder<bool>(
          future: File(image.path).exists(),
          builder: (_, snap) {
            if (snap.data == true) {
              return InteractiveViewer(
                child: Image.file(File(image.path)),
              );
            }
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.broken_image,
                    size: 80, color: Colors.grey),
                const SizedBox(height: 16),
                Text('Tên: ${image.title ?? "N/A"}',
                    style: const TextStyle(color: Colors.white)),
                const SizedBox(height: 8),
                Text(
                  'Đường dẫn:\n${image.path}',
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 11),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Ngày tạo: ${image.createdAt ?? "N/A"}',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}