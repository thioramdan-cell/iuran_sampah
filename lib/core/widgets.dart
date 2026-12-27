import 'package:flutter/material.dart';

import 'models.dart';
import 'store.dart';

class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.subtitle, this.action});
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(color: Colors.black54),
                  ),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(label, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});
  final StatusPembayaran status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      StatusPembayaran.lunas => (
        const Color(0xFFD1FAE5),
        const Color(0xFF065F46),
      ),
      StatusPembayaran.belumLunas => (
        const Color(0xFFFEE2E2),
        const Color(0xFF991B1B),
      ),
      StatusPembayaran.menungguVerifikasi => (
        const Color(0xFFFEF3C7),
        const Color(0xFF92400E),
      ),
      StatusPembayaran.ditolak => (
        const Color(0xFFE5E7EB),
        const Color(0xFF374151),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label.toUpperCase(),
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined, size: 48, color: Colors.black38),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class SimulasiBanner extends StatelessWidget {
  const SimulasiBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        border: Border.all(color: const Color(0xFFF59E0B)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Text(
        'Mode simulasi: data tersimpan lokal di perangkat/browser ini saja dan bukan pembayaran sungguhan.',
        style: TextStyle(fontSize: 12),
      ),
    );
  }
}

Future<bool> confirmDialog(BuildContext context, String message) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Konfirmasi'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Ya'),
        ),
      ],
    ),
  );
  return result ?? false;
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

String formatTanggal(String? iso) {
  if (iso == null) return '-';
  final d = DateTime.tryParse(iso);
  if (d == null) return iso;
  return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

Widget pembayaranTile(
  BuildContext context,
  AppStore store,
  Pembayaran p, {
  VoidCallback? onTap,
  Widget? trailing,
  bool showWarga = true,
}) {
  final warga = store.wargaById(p.wargaId);
  final tagihan = store.tagihanById(p.tagihanId);
  return Card(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: ListTile(
      onTap: onTap,
      leading: const CircleAvatar(child: Icon(Icons.receipt_long_outlined)),
      title: Text(
        showWarga
            ? '${warga?.nama ?? '-'} — ${tagihan?.label ?? '-'}'
            : 'Iuran ${tagihan?.label ?? '-'}',
      ),
      subtitle: Text(
        '${rupiah(p.jumlahBayar)}${p.metode != null ? ' • ${p.channel ?? p.metode}' : ''}',
      ),
      trailing: trailing ?? StatusPill(p.status),
    ),
  );
}
