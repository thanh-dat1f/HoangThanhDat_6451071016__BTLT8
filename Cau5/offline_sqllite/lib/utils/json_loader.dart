import 'dart:convert';
import 'package:flutter/services.dart';

class JsonLoader {
  static Future<List<Map<String, dynamic>>> loadDictionary() async {
    final raw  = await rootBundle.loadString('assets/dictionary.json');
    final list = jsonDecode(raw) as List;
    return list.cast<Map<String, dynamic>>();
  }
}