import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/models.dart';
import '../../core/store.dart';
import '../../core/widgets.dart';

List<Pembayaran> _milikSaya(AppStore store) {
  final warga = store.currentWarga;
  if (warga == null) return [];
  return store.pembayaranList.where((p) => p.wargaId == warga.id).toList()
    ..sort((a, b) => b.id.compareTo(a.id));
}

class WargaDashboardPage extends StatelessWidget {
  const WargaDashboardPage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final mine = _milikSaya(store);
        int count(StatusPembayaran s) =>
            mine.where((p) => p.status == s).length;
        return ListView(
          children: [
            PageTitle(
              'Dashboard Warga',
              subtitle: 'Selamat datang, ${store.currentUser?.name ?? ''}',
            ),
            const SimulasiBanner(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.count(
                crossAxisCount: MediaQuery.sizeOf(context).width >= 700 ? 3 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  StatCard(
                    label: 'Total Tagihan',
                    value: '${mine.length}',
                    icon: Icons.receipt,
                    color: Colors.blue,
                  ),
                  StatCard(
                    label: 'Sudah Lunas',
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
                ],
              ),
            ),
            const PageTitle('Riwayat Terbaru'),
            if (mine.isEmpty)
              const EmptyState(
                'Belum ada tagihan untuk akun ini. Hubungi admin desa.',
              ),
            for (final p in mine.take(5))
              pembayaranTile(context, store, p, showWarga: false),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

class TagihanSayaPage extends StatelessWidget {
  const TagihanSayaPage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final mine = _milikSaya(store);
        return ListView(
          children: [
            const PageTitle(
              'Tagihan Saya',
              subtitle: 'Pilih tagihan untuk membayar',
            ),
            const SimulasiBanner(),
            const SizedBox(height: 8),
            if (mine.isEmpty)
              const EmptyState(
                'Belum ada tagihan untuk akun ini. Hubungi admin desa.',
              ),
            for (final p in mine)
              pembayaranTile(
                context,
                store,
                p,
                showWarga: false,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        DetailTagihanPage(store: store, pembayaranId: p.id),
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

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key, required this.store});
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final mine = _milikSaya(store);
        return ListView(
          children: [
            const PageTitle('Riwayat Pembayaran'),
            if (mine.isEmpty) const EmptyState('Belum ada riwayat.'),
            for (final p in mine)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.receipt_long_outlined),
                  ),
                  title: Text(
                    'Iuran ${store.tagihanById(p.tagihanId)?.label ?? '-'}',
                  ),
                  subtitle: Text(
                    '${rupiah(p.jumlahBayar)} • ${formatTanggal(p.tanggalBayar)}',
                  ),
                  trailing: StatusPill(p.status),
                ),
              ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

/// Detail tagihan: QRIS statis simulasi, isi nominal, unggah bukti.
/// Status menjadi menunggu verifikasi admin, bukan lunas otomatis.
class DetailTagihanPage extends StatefulWidget {
  const DetailTagihanPage({
    super.key,
    required this.store,
    required this.pembayaranId,
  });
  final AppStore store;
  final int pembayaranId;

  @override
  State<DetailTagihanPage> createState() => _DetailTagihanPageState();
}

class _DetailTagihanPageState extends State<DetailTagihanPage> {
  final _nominal = TextEditingController();
  String? _channel;
  String? _buktiBase64;
  String? _buktiName;

  Pembayaran get _p => widget.store.pembayaranList.firstWhere(
    (e) => e.id == widget.pembayaranId,
  );

  @override
  void initState() {
    super.initState();
    _nominal.text = '${_p.jumlahBayar}';
    final aktif = widget.store.paymentSettings
        .where((s) => s.isActive)
        .toList();
    if (aktif.isNotEmpty) _channel = aktif.first.providerName;
  }

  @override
  void dispose() {
    _nominal.dispose();
    super.dispose();
  }

  Future<void> _pilihBukti() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 70,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    // Batas ukuran karena bukti disimpan lokal sebagai base64.
    if (bytes.length > 700 * 1024) {
      if (mounted) {
        showMessage(
          context,
          'Gambar terlalu besar untuk penyimpanan lokal. Pilih gambar yang lebih kecil.',
        );
      }
      return;
    }
    setState(() {
      _buktiBase64 = base64Encode(bytes);
      _buktiName = file.name;
    });
  }

  void _kirim() {
    final nominal = int.tryParse(_nominal.text);
    if (nominal == null || nominal <= 0) {
      showMessage(context, 'Isi nominal pembayaran yang benar.');
      return;
    }
    if (_channel == null) {
      showMessage(context, 'Pilih metode pembayaran.');
      return;
    }
    if (_buktiBase64 == null && _p.buktiBase64 == null) {
      showMessage(context, 'Unggah bukti pembayaran terlebih dahulu.');
      return;
    }
    final setting = widget.store.paymentSettings.firstWhere(
      (s) => s.providerName == _channel,
    );
    widget.store.uploadBukti(
      _p.id,
      nominal: nominal,
      metode: setting.type,
      channel: _channel,
      buktiBase64: _buktiBase64,
    );
    showMessage(
      context,
      'Bukti terkirim. Status menunggu verifikasi admin (bukan konfirmasi pembayaran sungguhan).',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final p = _p;
        final tagihan = widget.store.tagihanById(p.tagihanId);
        final aktif = widget.store.paymentSettings
            .where((s) => s.isActive)
            .toList();
        final bisaBayar =
            p.status == StatusPembayaran.belumLunas ||
            p.status == StatusPembayaran.ditolak;
        return Scaffold(
          appBar: AppBar(title: Text('Tagihan ${tagihan?.label ?? ''}')),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SimulasiBanner(),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Text(
                              'Iuran ${tagihan?.label ?? '-'}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              rupiah(tagihan?.jumlahIuran ?? 0),
                              style: const TextStyle(fontSize: 24),
                            ),
                            const SizedBox(height: 8),
                            StatusPill(p.status),
                            if (p.catatan != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Catatan admin: ${p.catatan}',
                                style: const TextStyle(color: Colors.red),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (p.status == StatusPembayaran.lunas)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Tagihan ini sudah lunas menurut catatan admin.',
                          ),
                        ),
                      )
                    else if (p.status == StatusPembayaran.menungguVerifikasi)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Bukti sudah terkirim dan menunggu verifikasi admin.',
                          ),
                        ),
                      )
                    else if (bisaBayar) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Text(
                                'QRIS Statis (Simulasi)',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'QR contoh untuk demo. Bukan QRIS sungguhan dan tidak memproses pembayaran.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 12),
                              QrImageView(
                                data:
                                    'QRIS STATIS SIMULASI - Iuran Sampah Desa Margamukti',
                                size: 220,
                                backgroundColor: Colors.white,
                              ),
                              const SizedBox(height: 8),
                              const Text('a.n. Bendahara Desa Margamukti'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              DropdownButtonFormField<String>(
                                initialValue: _channel,
                                decoration: const InputDecoration(
                                  labelText: 'Metode pembayaran',
                                ),
                                items: [
                                  for (final s in aktif)
                                    DropdownMenuItem(
                                      value: s.providerName,
                                      child: Text(
                                        s.accountNumber == null
                                            ? s.providerName
                                            : '${s.providerName} • ${s.accountNumber}',
                                      ),
                                    ),
                                ],
                                onChanged: (v) => setState(() => _channel = v),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _nominal,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Nominal yang dibayar (Rp)',
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: _pilihBukti,
                                icon: const Icon(Icons.upload_file_outlined),
                                label: Text(
                                  _buktiName == null
                                      ? 'Unggah Bukti Pembayaran'
                                      : 'Bukti: $_buktiName',
                                ),
                              ),
                              if (_buktiBase64 != null) ...[
                                const SizedBox(height: 12),
                                Image.memory(
                                  base64Decode(_buktiBase64!),
                                  height: 200,
                                  fit: BoxFit.contain,
                                ),
                              ],
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: _kirim,
                                child: const Text('Kirim Bukti ke Admin'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
