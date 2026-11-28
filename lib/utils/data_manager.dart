import 'dart:io';
import 'dart:convert';
import 'package:flutter/services.dart'; // Untuk membaca file dari assets
import 'package:path_provider/path_provider.dart';

class DataManager {
  static const _fileName = 'data.json';

  // Mendapatkan file data.json
  static Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$_fileName');
    if (!await file.exists()) {
      print('File not found, copying from assets...');
      await _copyFromAssets(file); // Salin dari assets jika tidak ada
    }
    return file;
  }

  // Salin file data.json dari assets ke ApplicationDocumentsDirectory
  static Future<void> _copyFromAssets(File file) async {
    try {
      final data = await rootBundle.loadString('assets/data/data.json');
      await file.writeAsString(data);
      print('File copied from assets to ${file.path}');
    } catch (e) {
      print('Error copying file from assets: $e');
    }
  }

  // Membaca data dari file
  static Future<Map<String, dynamic>> readData() async {
    try {
      final file = await _getFile();
      final content = await file.readAsString();
      final data = json.decode(content);

      // Pastikan journeyStats memiliki nilai default
      final journeyStats = data['journeyStats'] ?? {};
      data['journeyStats'] = {
        'walking': journeyStats['walking'] ?? 0.0,
        'cycling': journeyStats['cycling'] ?? 0.0,
        'bus': journeyStats['bus'] ?? 0.0,
      };

      // Hitung ulang totalKm
      data['totalKm'] = data['journeyStats']['walking'] +
          data['journeyStats']['cycling'] +
          data['journeyStats']['bus'];

      return data;
    } catch (e) {
      print('Error reading data: $e');
      return _getDefaultData();
    }
  }

  // Menulis data baru ke file
  static Future<void> writeData(Map<String, dynamic> data) async {
    try {
      final file = await _getFile();
      final copy = Map<String, dynamic>.from(data);
      copy.remove('totalKm'); // Jangan simpan totalKm
      final content = json.encode(copy);
      print('Writing data: $content');
      await file.writeAsString(content);
    } catch (e) {
      print('Error writing data: $e');
    }
  }

  // Menghapus file data.json dan memuat ulang dari assets
  static Future<void> resetData() async {
    try {
      final file = await _getFile();
      if (await file.exists()) {
        await file.delete();
        print('File data.json deleted');
      }
      await _copyFromAssets(file); // Salin ulang dari assets
    } catch (e) {
      print('Error resetting data: $e');
    }
  }

  // Data default jika terjadi kesalahan
  static Map<String, dynamic> _getDefaultData() {
    return {
      "profile": {"name": "Default User", "email": "default@example.com"},
      "journeyStats": {"walking": 0, "cycling": 0, "bus": 0},
    };
  }
}
