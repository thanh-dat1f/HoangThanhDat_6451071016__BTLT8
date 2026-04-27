import 'package:flutter/material.dart';
import '../models/category_model.dart';

class CategoryChipWidget extends StatelessWidget {
  final List<Category> categories;
  final int? selectedId; // null = "Tất cả"
  final ValueChanged<int?> onSelected;

  const CategoryChipWidget({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          // Chip "Tất cả"
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('Tất cả'),
              selected: selectedId == null,
              onSelected: (_) => onSelected(null),
              selectedColor: Colors.teal.shade100,
              checkmarkColor: Colors.teal,
            ),
          ),
          // Chip từng danh mục
          ...categories.map(
                (cat) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(cat.name),
                selected: selectedId == cat.id,
                onSelected: (_) => onSelected(cat.id),
                selectedColor: Colors.teal.shade100,
                checkmarkColor: Colors.teal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}