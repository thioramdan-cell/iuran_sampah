import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models.dart';
import '../../core/store.dart';
import '../../core/widgets.dart';

// ---------------- Data Warga ----------------
class WargaListPage extends StatefulWidget {
  const WargaListPage({super.key, required this.store});
  final AppStore store;

  @override
  State<WargaListPage> createState() => _WargaListPageState();
}

class _WargaListPageState extends State<WargaListPage> {
  String _query = '';

  Future<void> _form([Warga? warga]) async {
    final nama = TextEditingController(text: warga?.nama ?? '');
    final alamat = TextEditingController(text: warga?.alamat ?? '');
    final noHp = TextEditingController(text: warga?.noHp ?? '');
    final email = TextEditingController();
    final password = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(warga == null ? 'Tambah Warga' : 'Ubah Warga'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _text(nama, 'Nama'),
                  _text(alamat, 'Alamat'),
                  _text(noHp, 'Nomor HP', keyboard: TextInputType.phone),
                  if (warga == null) ...[
                    _text(
                      email,
                      'Email login',
                      keyboard: TextInputType.emailAddress,
                    ),
                    _text(password, 'Password awal', obscure: true),
                  ],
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
    );
    if (saved == true && mounted) {
      final error = widget.store.saveWarga(
        id: warga?.id,
        nama: nama.text.trim(),
        alamat: alamat.text.trim(),
        noHp: noHp.text.trim(),
        email: warga == null ? email.text : null,
        password: warga == null ? password.text : null,
      );
      if (error != null) showMessage(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final items = widget.store.wargaList
            .where((w) => w.nama.toLowerCase().contains(_query.toLowerCase()))
            .toList();
        return ListView(
          children: [
            PageTitle(
              'Data Warga',
              action: FilledButton.icon(
                onPressed: () => _form(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah Warga'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari nama warga',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty) const EmptyState('Tidak ada data warga.'),
            for (final w in items)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(child: Text(w.nama[0].toUpperCase())),
                  title: Text(w.nama),
                  subtitle: Text('${w.alamat}\n${w.noHp}'),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _form(w),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outlined,
                          color: Colors.red,
                        ),
                        onPressed: () async {
                          if (await confirmDialog(
                            context,
                            'Hapus warga ${w.nama} beserta akun dan pembayarannya?',
                          )) {
                            widget.store.deleteWarga(w.id);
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

Widget _text(
  TextEditingController c,
  String label, {
  bool obscure = false,
  TextInputType? keyboard,
  List<TextInputFormatter>? formatters,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: c,
      obscureText: obscure,
      keyboardType: keyboard,
      inputFormatters: formatters,
      decoration: InputDecoration(labelText: label),
      validator: (v) =>
          v == null || v.trim().isEmpty ? '$label wajib diisi' : null,
    ),
  );
}

// ---------------- Tagihan ----------------
class TagihanListPage extends StatefulWidget {
  const TagihanListPage({super.key, required this.store});
  final AppStore store;

  @override
  State<TagihanListPage> createState() => _TagihanListPageState();
}

class _TagihanListPageState extends State<TagihanListPage> {
  Future<void> _form([Tagihan? tagihan]) async {
    var bulan = tagihan?.bulan ?? DateTime.now().month;
    final tahun = TextEditingController(
      text: '${tagihan?.tahun ?? DateTime.now().year}',
    );
    final jumlah = TextEditingController(
      text: '${tagihan?.jumlahIuran ?? 15000}',
    );
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(tagihan == null ? 'Tambah Tagihan' : 'Ubah Tagihan'),
          content: SizedBox(
            width: 400,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: bulan,
                    decoration: const InputDecoration(labelText: 'Bulan'),
                    items: [
                      for (var b = 1; b <= 12; b++)
                        DropdownMenuItem(
                          value: b,
                          child: Text(Tagihan.namaBulan[b]),
                        ),
                    ],
                    onChanged: (v) => setLocal(() => bulan = v ?? bulan),
                  ),
                  const SizedBox(height: 12),
                  _text(
                    tahun,
                    'Tahun',
                    keyboard: TextInputType.number,
                    formatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  _text(
                    jumlah,
                    'Jumlah iuran (Rp)',
                    keyboard: TextInputType.number,
                    formatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ],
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
      final error = widget.store.saveTagihan(
        id: tagihan?.id,
        bulan: bulan,
        tahun: int.parse(tahun.text),
        jumlah: int.parse(jumlah.text),
      );
      if (error != null) showMessage(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        return ListView(
          children: [
            PageTitle(
              'Data Tagihan',
              subtitle: 'Tagihan dibuat admin per periode',
              action: FilledButton.icon(
                onPressed: () => _form(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah Tagihan'),
              ),
            ),
            if (widget.store.tagihanList.isEmpty)
              const EmptyState('Belum ada tagihan.'),
            for (final t in widget.store.tagihanList)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.calendar_month_outlined),
                  ),
                  title: Text(t.label),
                  subtitle: Text(
                    '${rupiah(t.jumlahIuran)} • ${widget.store.pembayaranList.where((p) => p.tagihanId == t.id).length} catatan pembayaran',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _form(t),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outlined,
                          color: Colors.red,
                        ),
                        onPressed: () async {
                          if (await confirmDialog(
                            context,
                            'Hapus tagihan ${t.label} beserta catatan pembayarannya?',
                          )) {
                            widget.store.deleteTagihan(t.id);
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

// ---------------- Kelola User ----------------
class UserListPage extends StatefulWidget {
  const UserListPage({super.key, required this.store});
  final AppStore store;

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  Future<void> _form([UserAccount? user]) async {
    final name = TextEditingController(text: user?.name ?? '');
    final email = TextEditingController(text: user?.email ?? '');
    final password = TextEditingController();
    var role = user?.role ?? Role.warga;
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text(user == null ? 'Tambah User' : 'Ubah User'),
          content: SizedBox(
            width: 420,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _text(name, 'Nama'),
                    _text(email, 'Email', keyboard: TextInputType.emailAddress),
                    DropdownButtonFormField<Role>(
                      initialValue: role,
                      decoration: const InputDecoration(labelText: 'Role'),
                      items: const [
                        DropdownMenuItem(
                          value: Role.admin,
                          child: Text('Admin'),
                        ),
                        DropdownMenuItem(
                          value: Role.warga,
                          child: Text('Warga'),
                        ),
                      ],
                      onChanged: (v) => setLocal(() => role = v ?? role),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextFormField(
                        controller: password,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: user == null
                              ? 'Password'
                              : 'Password baru (kosongkan bila tidak diubah)',
                        ),
                        validator: (v) =>
                            user == null && (v == null || v.length < 6)
                            ? 'Password minimal 6 karakter'
                            : null,
                      ),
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
      final error = widget.store.saveUser(
        id: user?.id,
        name: name.text.trim(),
        email: email.text,
        role: role,
        password: password.text.isEmpty ? null : password.text,
      );
      if (error != null) showMessage(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        return ListView(
          children: [
            PageTitle(
              'Kelola User',
              subtitle: 'Akun admin hanya dibuat dari sini oleh admin',
              action: FilledButton.icon(
                onPressed: () => _form(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah User'),
              ),
            ),
            for (final u in widget.store.users)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(child: Text(u.name[0].toUpperCase())),
                  title: Text(
                    '${u.name}${widget.store.currentUser?.id == u.id ? ' (Saya)' : ''}',
                  ),
                  subtitle: Text(u.email),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Chip(
                        label: Text(u.role == Role.admin ? 'Admin' : 'Warga'),
                        visualDensity: VisualDensity.compact,
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _form(u),
                      ),
                      if (widget.store.currentUser?.id != u.id)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outlined,
                            color: Colors.red,
                          ),
                          onPressed: () async {
                            if (await confirmDialog(
                              context,
                              'Hapus akun ${u.name}?',
                            )) {
                              final error = widget.store.deleteUser(u.id);
                              if (error != null && context.mounted) {
                                showMessage(context, error);
                              }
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
