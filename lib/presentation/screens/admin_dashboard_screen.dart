import 'package:flutter/material.dart';

import '../widgets/navbar.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(title: 'Admin Dashboard', showCart: false),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple.shade50, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Text(
                'Selamat Datang Kembali 👋',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.purple.shade400,
                ),
              ),
              Text(
                'Kelola toko, pantau penjualan, dan atur preferensi dengan cepat.',
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    _buildMenuCard(
                      context,
                      title: 'Kelola Produk',
                      icon: Icons.inventory_2,
                      color: Colors.blue,
                      onTap: () =>
                          Navigator.of(context).pushNamed('/admin-products'),
                    ),
                    _buildMenuCard(
                      context,
                      title: 'Daftar User',
                      icon: Icons.people,
                      color: Colors.green,
                      onTap: () =>
                          Navigator.of(context).pushNamed('/admin-users'),
                    ),
                    _buildMenuCard(
                      context,
                      title: 'Laporan Penjualan',
                      icon: Icons.analytics,
                      color: Colors.purple,
                      onTap: () =>
                          Navigator.of(context).pushNamed('/sales-report'),
                    ),
                    _buildMenuCard(
                      context,
                      title: 'Pengaturan Admin',
                      icon: Icons.settings,
                      color: Colors.orange,
                      onTap: () =>
                          Navigator.of(context).pushNamed('/admin-settings'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: color,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}







