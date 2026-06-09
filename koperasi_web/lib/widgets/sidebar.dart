import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../constants.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.path;
    final auth = Provider.of<AuthProvider>(context, listen: false);

    return Container(
      width: 250,
      color: AppConstants.primaryColor,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(24.0),
            child: Row(
              children: [
                Icon(Icons.account_balance, color: Colors.white, size: 32),
                SizedBox(width: 12),
                Text(
                  'KOPERASI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          Expanded(
            child: ListView(
              children: [
                _buildNavItem(context, Icons.dashboard, 'Dashboard', '/', currentRoute),
                _buildNavItem(context, Icons.people, 'Anggota', '/anggota', currentRoute),
                _buildNavItem(context, Icons.list_alt, 'Jenis Transaksi', '/jenis-transaksi', currentRoute),
                _buildNavItem(context, Icons.account_balance_wallet, 'Tabungan', '/tabungan', currentRoute),
                _buildNavItem(context, Icons.settings, 'Setting Bunga', '/setting', currentRoute),
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.white70),
            title: const Text('Logout', style: TextStyle(color: Colors.white70)),
            onTap: () {
              auth.logout();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, String title, String route, String currentRoute) {
    final isSelected = currentRoute == route;
    return Container(
      color: isSelected ? Colors.white.withOpacity(0.1) : Colors.transparent,
      child: ListTile(
        leading: Icon(icon, color: isSelected ? Colors.white : Colors.white70),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: () {
          if (!isSelected) {
            context.go(route);
          }
        },
      ),
    );
  }
}
