import 'package:flutter/material.dart';
import '../models/word_model.dart';

class WordTile extends StatelessWidget {
  final WordModel word;

  const WordTile({super.key, required this.word});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.teal.shade100,
          child: Text(
            word.word[0].toUpperCase(),
            style: TextStyle(
                color: Colors.teal.shade800,
                fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          word.word,
          style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          word.meaning,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
      ),
    );
  }
}