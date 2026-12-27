import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/store.dart';
import '../../core/theme.dart';
import '../admin_dashboard/dashboard_page.dart';
import '../admin_master/master_pages.dart';
import '../admin_pembayaran/pembayaran_pages.dart';
import '../laporan/laporan_page.dart';
import '../log_aktivitas/log_page.dart';
import '../warga/warga_pages.dart';

class _Destination {
  const _Destination(this.label, this.icon, this.page);
  final String label;
  final IconData icon;
  final Widget page;
}

/// Kerangka aplikasi: sidebar biru pada layar lebar (web),
/// top bar + drawer pada layar sempit (mobile), mengikuti pola Figma.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});
  final AppStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  List<_Destination> get _destinations {
    final store = widget.store;
    if (store.currentUser?.role == Role.admin) {
      return [
        _Destination(
          'Dashboard',
          Icons.dashboard_outlined,
          AdminDashboardPage(store: store),
        ),
        _Destination(
          'Data Warga',
          Icons.people_outlined,
          WargaListPage(store: store),
        ),
        _Destination(
          'Tagihan',
          Icons.receipt_outlined,
          TagihanListPage(store: store),
        ),
        _Destination(
          'Pembayaran',
          Icons.payments_outlined,
          PembayaranListPage(store: store),
        ),
        _Destination(
          'Verifikasi Pembayaran',
          Icons.verified_outlined,
          VerifikasiPage(store: store),
        ),
        _Destination(
          'Pengaturan Pembayaran',
          Icons.settings_outlined,
          PaymentSettingPage(store: store),
        ),
        _Destination(
          'Kelola User',
          Icons.manage_accounts_outlined,
          UserListPage(store: store),
        ),
        _Destination(
          'Log Aktivitas',
          Icons.history_outlined,
          LogAktivitasPage(store: store),
        ),
        _Destination(
          'Laporan',
          Icons.assessment_outlined,
          LaporanPage(store: store),
        ),
      ];
    }
    return [
      _Destination(
        'Dashboard',
        Icons.dashboard_outlined,
        WargaDashboardPage(store: store),
      ),
      _Destination(
        'Tagihan Saya',
        Icons.receipt_long_outlined,
        TagihanSayaPage(store: store),
      ),
      _Destination(
        'Riwayat Pembayaran',
        Icons.history_outlined,
        RiwayatPage(store: store),
      ),
    ];
  }

  Future<void> _logout() async {
    await widget.store.logout();
  }

  Widget _menuList(BuildContext context, {required bool inDrawer}) {
    final destinations = _destinations;
    final user = widget.store.currentUser;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          color: kSidebar,
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.recycling, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Iuran Sampah Desa',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Selamat datang, ${user?.name ?? ''}',
                style: const TextStyle(color: Colors.white),
              ),
              Text(
                user?.role == Role.admin ? 'Admin' : 'Warga',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        for (var i = 0; i < destinations.length; i++)
          ListTile(
            leading: Icon(destinations[i].icon),
            title: Text(destinations[i].label),
            selected: i == _index,
            selectedTileColor: kBackground,
            onTap: () {
              setState(() => _index = i);
              if (inDrawer) Navigator.pop(context);
            },
          ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Logout', style: TextStyle(color: Colors.red)),
          onTap: () async {
            if (inDrawer) Navigator.pop(context);
            await _logout();
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final destinations = _destinations;
    final index = _index.clamp(0, destinations.length - 1);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: 260,
              child: Material(
                color: Colors.white,
                child: _menuList(context, inDrawer: false),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: destinations[index].page),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(destinations[index].label)),
      drawer: Drawer(child: _menuList(context, inDrawer: true)),
      body: destinations[index].page,
    );
  }
}
