import 'dart:convert';
import 'package:flutter/services.dart';

class DataLoader {
  // Fungsi untuk memuat data dari JSON
  static Future<Map<String, dynamic>> loadData() async {
    try {
      final String jsonString =
          await rootBundle.loadString('assets/data/activitydata.json');
      final Map<String, dynamic> jsonData = jsonDecode(jsonString);

      return jsonData;
    } catch (e) {
      print('Error loading data from JSON: $e');
      return {}; // Mengembalikan data kosong jika terjadi error
    }
  }
}
