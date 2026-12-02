import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

/// Detail User berdasarkan ID (GET /users/{id}).
class UserDetailScreen extends StatefulWidget {
  final int id;

  const UserDetailScreen({super.key, required this.id});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late Future<User> futureUser;

  @override
  void initState() {
    super.initState();
    futureUser = _load();
  }

  Future<User> _load() async {
    final json = await ApiService.getUser(widget.id);
    return User.fromJson(json);
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(language.detailTitle),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<User>(
        future: futureUser,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.red, size: 50),
                    const SizedBox(height: 12),
                    Text(
                      snapshot.error.toString().replaceFirst('Exception: ', ''),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () => setState(() => futureUser = _load()),
                      child: Text(language.retry),
                    ),
                  ],
                ),
              ),
            );
          }

          final user = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.blue.shade100,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0] : '?',
                    style: const TextStyle(
                      fontSize: 32,
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  user.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.numbers),
                      title: const Text('ID'),
                      subtitle: Text('${user.id}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.email_outlined),
                      title: Text(language.email),
                      subtitle: Text(user.email),
                    ),
                    ListTile(
                      leading: const Icon(Icons.location_city),
                      title: Text(language.city),
                      subtitle: Text(user.city.isEmpty ? '-' : user.city),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
