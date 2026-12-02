import 'package:flutter/material.dart';

import '../models/admin.dart';
import '../services/admin_service.dart';
import 'admin_detail_screen.dart';

class AdminListTab extends StatefulWidget {
  const AdminListTab({super.key});

  @override
  State<AdminListTab> createState() => _AdminListTabState();
}

class _AdminListTabState extends State<AdminListTab> {
  late Future<List<Admin>> futureAdmins;

  @override
  void initState() {
    super.initState();
    futureAdmins = AdminService.getAdmins();
  }

  void refreshData() {
    setState(() {
      futureAdmins = AdminService.getAdmins();
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmDelete(Admin admin) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Admin?'),
        content: Text('Admin "${admin.name}" (ID ${admin.id}) akan dihapus.'),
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
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await AdminService.deleteAdmin(admin.id);
    if (!mounted) return;

    _showMessage(success
        ? 'Admin ID ${admin.id} berhasil dihapus'
        : 'Gagal menghapus admin: ID ${admin.id} tidak ditemukan');
    refreshData();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Admin>>(
      future: futureAdmins,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 50),
                const SizedBox(height: 12),
                const Text('Gagal mengambil data admin'),
                ElevatedButton(
                  onPressed: refreshData,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        final admins = snapshot.data ?? [];

        if (admins.isEmpty) {
          return const Center(child: Text('Tidak ada data admin'));
        }

        return RefreshIndicator(
          onRefresh: () async => refreshData(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: admins.length,
            itemBuilder: (context, index) {
              final admin = admins[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.deepPurple.shade100,
                    child: const Icon(Icons.admin_panel_settings,
                        color: Colors.deepPurple),
                  ),
                  title: Text(
                    admin.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('ID ${admin.id} • ${admin.department}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: 'Hapus admin',
                    onPressed: () => _confirmDelete(admin),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminDetailScreen(id: admin.id),
                      ),
                    ).then((deleted) {
                      refreshData();
                      if (deleted == true) {
                        _showMessage('Admin ID ${admin.id} berhasil dihapus');
                      }
                    });
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}
