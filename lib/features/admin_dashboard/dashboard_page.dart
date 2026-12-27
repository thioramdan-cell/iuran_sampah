import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/store.dart';
import '../../core/widgets.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        int count(StatusPembayaran s) =>
            store.pembayaranList.where((p) => p.status == s).length;
        final terbaru = [...store.pembayaranList]
          ..sort((a, b) => b.id.compareTo(a.id));
        final cards = [
          StatCard(
            label: 'Total Warga',
            value: '${store.wargaList.length}',
            icon: Icons.people,
            color: Colors.blue,
          ),
          StatCard(
            label: 'Total Tagihan',
            value: '${store.tagihanList.length}',
            icon: Icons.receipt,
            color: Colors.indigo,
          ),
          StatCard(
            label: 'Pembayaran Lunas',
            value: '${count(StatusPembayaran.lunas)}',
            icon: Icons.check_circle,
            color: Colors.green,
          ),
          StatCard(
            label: 'Belum Lunas',
            value: '${count(StatusPembayaran.belumLunas)}',
            icon: Icons.pending,
            color: Colors.red,
          ),
          StatCard(
            label: 'Menunggu Verifikasi',
            value: '${count(StatusPembayaran.menungguVerifikasi)}',
            icon: Icons.hourglass_top,
            color: Colors.orange,
          ),
          StatCard(
            label: 'Ditolak',
            value: '${count(StatusPembayaran.ditolak)}',
            icon: Icons.cancel,
            color: Colors.grey,
          ),
        ];
        return ListView(
          children: [
            PageTitle(
              'Dashboard Admin',
              subtitle: 'Selamat datang, ${store.currentUser?.name ?? ''}',
            ),
            const SimulasiBanner(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 900
                      ? 3
                      : constraints.maxWidth >= 560
                      ? 3
                      : 2;
                  return GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.25,
                    children: cards,
                  );
                },
              ),
            ),
            const PageTitle('Pembayaran Terbaru'),
            if (terbaru.isEmpty) const EmptyState('Belum ada pembayaran.'),
            for (final p in terbaru.take(10)) pembayaranTile(context, store, p),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}
