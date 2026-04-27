import 'package:flutter/material.dart';
import '../views/note_list_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bài 1 - Ghi Chú SQLite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.amber.shade700,
          foregroundColor: Colors.white,
        ),
      ),
      home: const NoteListScreen(),
    );
  }
}