import 'package:flutter/material.dart';

import '../../core/store.dart';
import '../../core/widgets.dart';

class LogAktivitasPage extends StatefulWidget {
  const LogAktivitasPage({super.key, required this.store});
  final AppStore store;

  @override
  State<LogAktivitasPage> createState() => _LogAktivitasPageState();
}

class _LogAktivitasPageState extends State<LogAktivitasPage> {
  String _query = '';

  Color _color(String aksi) => switch (aksi) {
    'login' => Colors.green,
    'logout' => Colors.grey,
    'hapus' || 'verifikasi_tolak' => Colors.red,
    'verifikasi_setujui' => Colors.green,
    'upload_bukti' => Colors.orange,
    _ => Colors.blue,
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final items = widget.store.logs
            .where(
              (l) =>
                  l.deskripsi.toLowerCase().contains(_query.toLowerCase()) ||
                  l.aksi.toLowerCase().contains(_query.toLowerCase()),
            )
            .toList();
        return ListView(
          children: [
            const PageTitle(
              'Log Aktivitas',
              subtitle: 'Catatan aktivitas di perangkat ini',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari deskripsi atau aksi',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty) const EmptyState('Tidak ada log aktivitas.'),
            for (final l in items)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _color(l.aksi).withValues(alpha: 0.15),
                    child: Icon(Icons.history, color: _color(l.aksi)),
                  ),
                  title: Text(l.deskripsi),
                  subtitle: Text('${l.userName} • ${formatTanggal(l.waktu)}'),
                  trailing: Chip(
                    label: Text(l.aksi),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}
