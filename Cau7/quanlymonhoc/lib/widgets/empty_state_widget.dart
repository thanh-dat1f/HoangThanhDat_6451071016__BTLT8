import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  final String   message;
  final IconData icon;
  const EmptyStateWidget(
      {super.key, this.message = 'Trống', this.icon = Icons.inbox});
  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 70, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(message,
                style: TextStyle(
                    color: Colors.grey.shade500, fontSize: 16)),
          ],
        ),
      );
}