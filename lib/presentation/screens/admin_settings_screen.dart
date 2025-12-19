import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/admin_settings_provider.dart';
import '../widgets/navbar.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(title: 'Pengaturan Admin', showCart: false),
      body: Consumer<AdminSettingsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionTitle('Notifikasi'),
              SwitchListTile.adaptive(
                value: provider.lowStockAlert,
                onChanged: provider.toggleLowStockAlert,
                title: const Text('Peringatan stok menipis'),
                subtitle: const Text(
                  'Kirim notifikasi ketika stok kurang dari 5 item',
                ),
              ),
              SwitchListTile.adaptive(
                value: provider.autoRestockSuggestion,
                onChanged: provider.toggleAutoRestock,
                title: const Text('Saran restok otomatis'),
                subtitle: const Text(
                  'Tampilkan rekomendasi restok pada dashboard',
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Tampilan'),
              SwitchListTile.adaptive(
                value: provider.useDarkMode,
                onChanged: provider.toggleDarkMode,
                title: const Text('Mode gelap admin'),
                subtitle: const Text('Cocok untuk bekerja di malam hari'),
              ),
              Card(
                margin: const EdgeInsets.only(top: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Versi Aplikasi'),
                  subtitle: const Text('0.1.0'),
                  trailing: TextButton(
                    onPressed: () {},
                    child: const Text('Cek Update'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}


