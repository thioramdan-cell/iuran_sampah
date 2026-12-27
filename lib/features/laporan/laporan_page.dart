import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models.dart';
import '../../core/store.dart';
import '../../core/widgets.dart';

class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key, required this.store});
  final AppStore store;

  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  int? _tagihanId;

  String _rekapCsv() {
    final store = widget.store;
    final rows = <String>['Periode;Warga;Nominal;Status;Metode;Tanggal Bayar'];
    final items = store.pembayaranList
        .where((p) => _tagihanId == null || p.tagihanId == _tagihanId)
        .toList();
    for (final p in items) {
      rows.add(
        [
          store.tagihanById(p.tagihanId)?.label ?? '-',
          store.wargaById(p.wargaId)?.nama ?? '-',
          '${p.jumlahBayar}',
          p.status.label,
          p.channel ?? p.metode ?? '-',
          formatTanggal(p.tanggalBayar),
        ].join(';'),
      );
    }
    return rows.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final items = store.pembayaranList
            .where((p) => _tagihanId == null || p.tagihanId == _tagihanId)
            .toList();
        final lunas = items
            .where((p) => p.status == StatusPembayaran.lunas)
            .toList();
        final totalLunas = lunas.fold<int>(0, (sum, p) => sum + p.jumlahBayar);
        return ListView(
          children: [
            PageTitle(
              'Laporan',
              subtitle: 'Ringkasan pembayaran iuran',
              action: FilledButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: _rekapCsv()));
                  if (context.mounted) {
                    showMessage(
                      context,
                      'Rekap CSV disalin. Tempel ke Excel untuk disimpan.',
                    );
                  }
                },
                icon: const Icon(Icons.copy_outlined),
                label: const Text('Salin Rekap CSV'),
              ),
            ),
            const SimulasiBanner(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: DropdownButtonFormField<int?>(
                initialValue: _tagihanId,
                decoration: const InputDecoration(labelText: 'Periode'),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Semua periode'),
                  ),
                  for (final t in store.tagihanList)
                    DropdownMenuItem(value: t.id, child: Text(t.label)),
                ],
                onChanged: (v) => setState(() => _tagihanId = v),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                crossAxisCount: MediaQuery.sizeOf(context).width >= 700 ? 3 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: [
                  StatCard(
                    label: 'Total Catatan',
                    value: '${items.length}',
                    icon: Icons.receipt,
                    color: Colors.blue,
                  ),
                  StatCard(
                    label: 'Lunas',
                    value: '${lunas.length}',
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                  StatCard(
                    label: 'Total Terkumpul',
                    value: rupiah(totalLunas),
                    icon: Icons.savings_outlined,
                    color: Colors.teal,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty) const EmptyState('Tidak ada data laporan.'),
            for (final p in items) pembayaranTile(context, store, p),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}
