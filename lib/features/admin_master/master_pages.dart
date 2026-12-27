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

    try {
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
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Email login wajib diisi';
                          }
                          if (!v.contains('@')) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
                      ),
                      _text(
                        password,
                        'Password awal',
                        obscure: true,
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Password awal wajib diisi';
                          }
                          if (v.length < 6) {
                            return 'Password minimal 6 karakter';
                          }
                          return null;
                        },
                      ),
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
          email: warga == null ? email.text.trim() : null,
          password: warga == null ? password.text : null,
        );
        if (error != null && mounted) {
          showMessage(context, error);
        }
      }
    } finally {
      nama.dispose();
      alamat.dispose();
      noHp.dispose();
      email.dispose();
      password.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final q = _query.trim().toLowerCase();
        final items = widget.store.wargaList.where((w) {
          if (q.isEmpty) return true;
          return w.nama.toLowerCase().contains(q) ||
              w.alamat.toLowerCase().contains(q) ||
              w.noHp.contains(q);
        }).toList();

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
                  hintText: 'Cari nama, alamat, atau nomor HP warga',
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
                  leading: CircleAvatar(
                    child: Text(
                      w.nama.isNotEmpty ? w.nama[0].toUpperCase() : '?',
                    ),
                  ),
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
  String? Function(String?)? validator,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: c,
      obscureText: obscure,
      keyboardType: keyboard,
      inputFormatters: formatters,
      decoration: InputDecoration(labelText: label),
      validator: validator ??
          (v) => v == null || v.trim().isEmpty ? '$label wajib diisi' : null,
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

    try {
      final saved = await showDialog<bool>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setLocal) => AlertDialog(
            title: Text(tagihan == null ? 'Tambah Tagihan' : 'Ubah Tagihan'),
            content: SizedBox(
              width: 400,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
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
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Tahun wajib diisi';
                          }
                          final val = int.tryParse(v.trim());
                          if (val == null || v.trim().length != 4 || val < 2000 || val > 2100) {
                            return 'Tahun tidak valid (contoh: 2026)';
                          }
                          return null;
                        },
                      ),
                      _text(
                        jumlah,
                        'Jumlah iuran (Rp)',
                        keyboard: TextInputType.number,
                        formatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Jumlah iuran wajib diisi';
                          }
                          final val = int.tryParse(v.trim());
                          if (val == null || val <= 0) {
                            return 'Jumlah iuran harus lebih dari 0';
                          }
                          return null;
                        },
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
        final error = widget.store.saveTagihan(
          id: tagihan?.id,
          bulan: bulan,
          tahun: int.parse(tahun.text.trim()),
          jumlah: int.parse(jumlah.text.trim()),
        );
        if (error != null && mounted) {
          showMessage(context, error);
        }
      }
    } finally {
      tahun.dispose();
      jumlah.dispose();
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
  String _query = '';

  Future<void> _form([UserAccount? user]) async {
    final name = TextEditingController(text: user?.name ?? '');
    final email = TextEditingController(text: user?.email ?? '');
    final password = TextEditingController();
    var role = user?.role ?? Role.warga;
    final formKey = GlobalKey<FormState>();

    try {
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
                      _text(
                        email,
                        'Email',
                        keyboard: TextInputType.emailAddress,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Email wajib diisi';
                          }
                          if (!v.contains('@')) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
                      ),
                      DropdownButtonFormField<Role>(
                        initialValue: role,
                        decoration: const InputDecoration(labelText: 'Role'),
                        items: [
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
                          validator: (v) {
                            if (user == null && (v == null || v.isEmpty)) {
                              return 'Password wajib diisi';
                            }
                            if (v != null && v.isNotEmpty && v.length < 6) {
                              return 'Password minimal 6 karakter';
                            }
                            return null;
                          },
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
          email: email.text.trim(),
          role: role,
          password: password.text.isEmpty ? null : password.text,
        );
        if (error != null && mounted) {
          showMessage(context, error);
        }
      }
    } finally {
      name.dispose();
      email.dispose();
      password.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final q = _query.trim().toLowerCase();
        final items = widget.store.users.where((u) {
          if (q.isEmpty) return true;
          return u.name.toLowerCase().contains(q) ||
              u.email.toLowerCase().contains(q);
        }).toList();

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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari nama atau email user',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            const SizedBox(height: 8),
            if (items.isEmpty) const EmptyState('Tidak ada user.'),
            for (final u in items)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      u.name.isNotEmpty ? u.name[0].toUpperCase() : '?',
                    ),
                  ),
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
