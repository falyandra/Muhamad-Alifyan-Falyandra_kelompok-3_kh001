// main.dart 

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';
import 'screens/admin_list_tab.dart';
import 'screens/user_list_tab.dart';
import 'services/admin_service.dart';
import 'services/api_service.dart';

void main() {
  runApp(const MyApp());
}

// ==========================================
// MAIN APP
// ==========================================

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale locale = const Locale('id');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'API Method Tester',
      locale: locale,

      supportedLocales: const [
        Locale('id'),
        Locale('en'),
      ],

      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
      ),

      home: HomeScreen(
        onLanguageChanged: (value) {
          setState(() {
            locale = Locale(value);
          });
        },
      ),
    );
  }
}

// ==========================================
// HOME - TAB USER & ADMIN
// ==========================================

class HomeScreen extends StatefulWidget {
  final Function(String) onLanguageChanged;

  const HomeScreen({
    super.key,
    required this.onLanguageChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Diubah saat reset agar kedua tab dimuat ulang
  int refreshToken = 0;

  Future<void> _showStorageInfo() async {
    final userPath = await ApiService.getJsonFilePath();
    final adminFile = await AdminService.getJsonFilePath();
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Penyimpanan File JSON'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Data tersimpan secara permanen di file JSON lokal:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('User:', style: TextStyle(fontSize: 12)),
            SelectableText(
              userPath,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Admin:', style: TextStyle(fontSize: 12)),
            SelectableText(
              adminFile,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Colors.blueGrey,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _resetData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Data JSON?'),
        content: const Text(
          'Apakah Anda yakin ingin mengembalikan data User dan Admin ke daftar awal?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await ApiService.resetToDefault();
    await AdminService.resetToDefault();
    if (!mounted) return;

    setState(() => refreshToken++);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data JSON berhasil di-reset ke data awal'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('API Method Tester'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.info_outline),
              tooltip: 'Lokasi File JSON',
              onPressed: _showStorageInfo,
            ),
            IconButton(
              icon: const Icon(Icons.restore),
              tooltip: 'Reset Data JSON ke Awal',
              onPressed: _resetData,
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.language),
              onSelected: widget.onLanguageChanged,
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'id', child: Text('Bahasa Indonesia')),
                PopupMenuItem(value: 'en', child: Text('English')),
              ],
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.people), text: 'User'),
              Tab(icon: Icon(Icons.admin_panel_settings), text: 'Admin'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            UserListTab(key: ValueKey('users-$refreshToken')),
            AdminListTab(key: ValueKey('admins-$refreshToken')),
          ],
        ),
      ),
    );
  }
}
