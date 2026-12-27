import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models.dart';
import '../../core/store.dart';
import '../../core/widgets.dart';

Widget _buktiImage(String? base64) {
  if (base64 == null || base64.isEmpty) {
    return const Text(
      'Bukti pembayaran belum diunggah.',
      style: TextStyle(color: Colors.black54),
    );
  }
  try {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.memory(
        base64Decode(base64),
        height: 260,
        width: double.infinity,
        fit: BoxFit.contain,
      ),
    );
  } catch (_) {
    return const Text('Bukti tidak dapat ditampilkan.');
  }
}

Future<void> showPembayaranDetail(
  BuildContext context,
  AppStore store,
  Pembayaran p,
) {
  final warga = store.wargaById(p.wargaId);
  final tagihan = store.tagihanById(p.tagihanId);
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Pembayaran ${tagihan?.label ?? ''}'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Warga: ${warga?.nama ?? '-'}'),
              Text('Nominal: ${rupiah(p.jumlahBayar)}'),
              Text('Metode: ${p.channel ?? p.metode ?? '-'}'),
              const SizedBox(height: 8),
              StatusPill(p.status),
              if (p.catatan != null) ...[
                const SizedBox(height: 8),
                Text('Catatan: ${p.catatan}'),
              ],
              const SizedBox(height: 12),
              _buktiImage(p.buktiBase64),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );
}

// ---------------- Data Pembayaran ----------------
class PembayaranListPage extends StatefulWidget {
  const PembayaranListPage({super.key, required this.store});
  final AppStore store;

  @override
  State<PembayaranListPage> createState() => _PembayaranListPageState();
}

class _PembayaranListPageState extends State<PembayaranListPage> {
  StatusPembayaran? _filter;

  Future<void> _form([Pembayaran? pembayaran]) async {
    final store = widget.store;
    if (store.wargaList.isEmpty || store.tagihanList.isEmpty) {
      showMessage(context, 'Buat data warga dan tagihan terlebih dahulu.');
      return;
    }
    var wargaId = pembayaran?.wargaId ?? store.wargaList.first.id;
    var tagihanId = pembayaran?.tagihanId ?? store.tagihanList.first.id;
    var status = pembayaran?.status ?? StatusPembayaran.belumLunas;
    final jumlah = TextEditingController(
      text: '${pembayaran?.jumlahBayar ?? store.tagihanList.first.jumlahIuran}',
    );
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(
            pembayaran == null ? 'Tambah Pembayaran' : 'Ubah Pembayaran',
          ),
          content: SizedBox(
            width: 440,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: wargaId,
                      decoration: const InputDecoration(labelText: 'Warga'),
                      items: [
                        for (final w in store.wargaList)
                          DropdownMenuItem(value: w.id, child: Text(w.nama)),
                      ],
                      onChanged: (v) => setLocal(() => wargaId = v ?? wargaId),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: tagihanId,
                      decoration: const InputDecoration(labelText: 'Tagihan'),
                      items: [
                        for (final t in store.tagihanList)
                          DropdownMenuItem(value: t.id, child: Text(t.label)),
                      ],
                      onChanged: (v) => setLocal(() {
                        tagihanId = v ?? tagihanId;
                        jumlah.text =
                            '${store.tagihanById(tagihanId)?.jumlahIuran ?? 0}';
                      }),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextFormField(
                        controller: jumlah,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Jumlah bayar (Rp)',
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Wajib diisi' : null,
                      ),
                    ),
                    DropdownButtonFormField<StatusPembayaran>(
                      initialValue: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: [
                        for (final s in StatusPembayaran.values)
                          DropdownMenuItem(value: s, child: Text(s.label)),
                      ],
                      onChanged: (v) => setLocal(() => status = v ?? status),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(context, true);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (saved == true && mounted) {
      final error = store.savePembayaran(
        id: pembayaran?.id,
        wargaId: wargaId,
        tagihanId: tagihanId,
        jumlahBayar: int.parse(jumlah.text),
        status: status,
        metode: pembayaran?.metode,
        channel: pembayaran?.channel,
      );
      if (error != null) showMessage(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final items =
            widget.store.pembayaranList
                .where((p) => _filter == null || p.status == _filter)
                .toList()
              ..sort((a, b) => b.id.compareTo(a.id));
        return ListView(
          children: [
            PageTitle(
              'Data Pembayaran',
              action: FilledButton.icon(
                onPressed: () => _form(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah Pembayaran'),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Semua'),
                    selected: _filter == null,
                    onSelected: (_) => setState(() => _filter = null),
                  ),
                  for (final s in StatusPembayaran.values) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(s.label),
                      selected: _filter == s,
                      onSelected: (_) => setState(() => _filter = s),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty) const EmptyState('Tidak ada pembayaran.'),
            for (final p in items)
              pembayaranTile(
                context,
                widget.store,
                p,
                onTap: () => showPembayaranDetail(context, widget.store, p),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusPill(p.status),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _form(p),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outlined,
                        color: Colors.red,
                      ),
                      onPressed: () async {
                        if (await confirmDialog(
                          context,
                          'Hapus catatan pembayaran ini?',
                        )) {
                          widget.store.deletePembayaran(p.id);
                        }
                      },
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

// ---------------- Verifikasi ----------------
class VerifikasiPage extends StatelessWidget {
  const VerifikasiPage({super.key, required this.store});
  final AppStore store;

  Future<void> _tolak(BuildContext context, Pembayaran p) async {
    final catatan = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak Pembayaran'),
        content: TextField(
          controller: catatan,
          decoration: const InputDecoration(
            labelText: 'Catatan penolakan',
            hintText: 'Mis. nominal tidak sesuai',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );
    if (ok == true) {
      store.verifikasi(
        p.id,
        setujui: false,
        catatan: catatan.text.trim().isEmpty ? null : catatan.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.pembayaranList
            .where((p) => p.status == StatusPembayaran.menungguVerifikasi)
            .toList();
        return ListView(
          children: [
            const PageTitle(
              'Verifikasi Pembayaran',
              subtitle: 'Periksa bukti, lalu setujui atau tolak secara manual',
            ),
            const SimulasiBanner(),
            const SizedBox(height: 8),
            if (items.isEmpty)
              const EmptyState('Tidak ada pembayaran menunggu verifikasi.'),
            for (final p in items)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${store.wargaById(p.wargaId)?.nama ?? '-'} — ${store.tagihanById(p.tagihanId)?.label ?? '-'}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${rupiah(p.jumlahBayar)} • ${p.channel ?? p.metode ?? '-'}',
                      ),
                      const SizedBox(height: 8),
                      _buktiImage(p.buktiBase64),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () =>
                                  store.verifikasi(p.id, setujui: true),
                              icon: const Icon(Icons.check),
                              label: const Text('Setujui'),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _tolak(context, p),
                              icon: const Icon(Icons.close, color: Colors.red),
                              label: const Text(
                                'Tolak',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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

// ---------------- Pengaturan Pembayaran ----------------
class PaymentSettingPage extends StatefulWidget {
  const PaymentSettingPage({super.key, required this.store});
  final AppStore store;

  @override
  State<PaymentSettingPage> createState() => _PaymentSettingPageState();
}

class _PaymentSettingPageState extends State<PaymentSettingPage> {
  Future<void> _form([PaymentSetting? setting]) async {
    var type = setting?.type ?? 'bank';
    final provider = TextEditingController(text: setting?.providerName ?? '');
    final accountNumber = TextEditingController(
      text: setting?.accountNumber ?? '',
    );
    final accountName = TextEditingController(text: setting?.accountName ?? '');
    var isActive = setting?.isActive ?? true;
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(
            setting == null
                ? 'Tambah Pengaturan Pembayaran'
                : 'Ubah Pengaturan Pembayaran',
          ),
          content: SizedBox(
            width: 440,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: type,
                      decoration: const InputDecoration(labelText: 'Jenis'),
                      items: const [
                        DropdownMenuItem(value: 'qris', child: Text('QRIS')),
                        DropdownMenuItem(value: 'bank', child: Text('Bank')),
                        DropdownMenuItem(
                          value: 'ewallet',
                          child: Text('E-Wallet'),
                        ),
                      ],
                      onChanged: (v) => setLocal(() => type = v ?? type),
                    ),
                    const SizedBox(height: 12),
                    _field(provider, 'Nama penyedia'),
                    _field(
                      accountNumber,
                      'Nomor rekening / HP (boleh kosong)',
                      required: false,
                    ),
                    _field(
                      accountName,
                      'Atas nama (boleh kosong)',
                      required: false,
                    ),
                    SwitchListTile(
                      title: const Text('Aktif'),
                      value: isActive,
                      onChanged: (v) => setLocal(() => isActive = v),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(context, true);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      widget.store.savePaymentSetting(
        id: setting?.id,
        type: type,
        providerName: provider.text.trim(),
        accountNumber: accountNumber.text.trim().isEmpty
            ? null
            : accountNumber.text.trim(),
        accountName: accountName.text.trim().isEmpty
            ? null
            : accountName.text.trim(),
        isActive: isActive,
      );
    }
  }

  Widget _field(TextEditingController c, String label, {bool required = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        decoration: InputDecoration(labelText: label),
        validator: required
            ? (v) => v == null || v.trim().isEmpty ? 'Wajib diisi' : null
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        return ListView(
          children: [
            PageTitle(
              'Pengaturan Pembayaran',
              subtitle: 'QRIS statis, rekening bank, dan e-wallet',
              action: FilledButton.icon(
                onPressed: () => _form(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              ),
            ),
            const SimulasiBanner(),
            const SizedBox(height: 8),
            if (widget.store.paymentSettings.isEmpty)
              const EmptyState('Belum ada pengaturan pembayaran.'),
            for (final s in widget.store.paymentSettings)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(
                      s.type == 'qris'
                          ? Icons.qr_code_2
                          : s.type == 'bank'
                          ? Icons.account_balance_outlined
                          : Icons.wallet_outlined,
                    ),
                  ),
                  title: Text(s.providerName),
                  subtitle: Text(
                    [
                      s.type.toUpperCase(),
                      if (s.accountNumber != null) s.accountNumber!,
                      if (s.accountName != null) 'a.n. ${s.accountName}',
                    ].join(' • '),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: s.isActive,
                        onChanged: (_) =>
                            widget.store.togglePaymentSetting(s.id),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _form(s),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outlined,
                          color: Colors.red,
                        ),
                        onPressed: () async {
                          if (await confirmDialog(
                            context,
                            'Hapus ${s.providerName}?',
                          )) {
                            widget.store.deletePaymentSetting(s.id);
                          }
                        },
                      ),
                    ],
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
