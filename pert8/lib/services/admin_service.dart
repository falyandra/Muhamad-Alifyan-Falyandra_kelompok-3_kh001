import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';
import '../models/admin.dart';

/// Service Admin. Data disimpan di file `admins.json` (HP/desktop) atau
/// LocalStorage browser (web), sama seperti `ApiService` untuk User.
class AdminService {
  static const String fileName = 'admins.json';
  static const String webStorageKey = 'admins_json';

  static Future<io.File?> _getLocalFile() async {
    if (kIsWeb) return null;
    final directory = await getApplicationDocumentsDirectory();
    return io.File('${directory.path}/$fileName');
  }

  /// Lokasi penyimpanan data Admin (untuk ditampilkan di UI).
  static Future<String> getJsonFilePath() async {
    if (kIsWeb) {
      return 'Browser LocalStorage (Web)\nKey: "$webStorageKey"';
    }
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$fileName';
  }

  static Future<List<dynamic>> _readJsonFile() async {
    final prefs = await SharedPreferences.getInstance();

    if (kIsWeb) {
      final cached = prefs.getString(webStorageKey);
      if (cached != null && cached.isNotEmpty) {
        try {
          return jsonDecode(cached) as List<dynamic>;
        } catch (_) {}
      }
      final initial = _defaultAdmins();
      await prefs.setString(webStorageKey, jsonEncode(initial));
      return initial;
    }

    try {
      final file = await _getLocalFile();
      if (file != null && await file.exists()) {
        final contents = await file.readAsString();
        if (contents.trim().isNotEmpty) {
          return jsonDecode(contents) as List<dynamic>;
        }
      }
      final initial = _defaultAdmins();
      if (file != null) {
        await file.writeAsString(
          const JsonEncoder.withIndent('  ').convert(initial),
        );
      }
      return initial;
    } catch (_) {
      final cached = prefs.getString(webStorageKey);
      if (cached != null && cached.isNotEmpty) {
        return jsonDecode(cached) as List<dynamic>;
      }
      return _defaultAdmins();
    }
  }

  static Future<void> _writeJsonFile(List<dynamic> admins) async {
    final jsonString = const JsonEncoder.withIndent('  ').convert(admins);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(webStorageKey, jsonString);

    if (!kIsWeb) {
      try {
        final file = await _getLocalFile();
        if (file != null) await file.writeAsString(jsonString);
      } catch (e) {
        debugPrint('Gagal menulis file admin: $e');
      }
    }
  }

  /// GET: mengambil seluruh data Admin.
  static Future<List<Admin>> getAdmins() async {
    await Future.delayed(const Duration(milliseconds: 250));
    final data = await _readJsonFile();
    return data
        .map((e) => Admin.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  /// GET: mengambil satu data Admin berdasarkan ID.
  static Future<Admin> getAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    final data = await _readJsonFile();
    final index = data.indexWhere((e) => e['id'] == id);

    if (index == -1) {
      throw Exception('Data admin dengan ID $id tidak ditemukan');
    }
    return Admin.fromJson(Map<String, dynamic>.from(data[index] as Map));
  }

  /// DELETE: menghapus data Admin berdasarkan ID.
  /// Mengembalikan true bila berhasil, false bila ID tidak ditemukan.
  static Future<bool> deleteAdmin(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final data = await _readJsonFile();
    final index = data.indexWhere((e) => e['id'] == id);

    if (index == -1) return false;

    data.removeAt(index);
    await _writeJsonFile(data);
    return true;
  }

  /// Mengembalikan data Admin ke data awal.
  static Future<void> resetToDefault() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(webStorageKey);

    if (!kIsWeb) {
      try {
        final file = await _getLocalFile();
        if (file != null && await file.exists()) await file.delete();
      } catch (_) {}
    }

    await _writeJsonFile(_defaultAdmins());
  }

  // ID Admin memakai rumus 2000 + N (lihat PracticumConfig).
  static List<Map<String, dynamic>> _defaultAdmins() {
    final base = PracticumConfig.adminId;
    return [
      {
        'id': base,
        'name': 'Admin Utama',
        'email': 'admin.utama@kampus.ac.id',
        'department': 'Teknologi Informasi',
      },
      {
        'id': base + 1,
        'name': 'Siti Rahmawati',
        'email': 'siti.rahmawati@kampus.ac.id',
        'department': 'Akademik',
      },
      {
        'id': base + 2,
        'name': 'Budi Santoso',
        'email': 'budi.santoso@kampus.ac.id',
        'department': 'Keuangan',
      },
      {
        'id': base + 3,
        'name': 'Dewi Lestari',
        'email': 'dewi.lestari@kampus.ac.id',
        'department': 'Kemahasiswaan',
      },
    ];
  }
}
