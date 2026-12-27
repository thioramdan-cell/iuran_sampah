import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

String hashPassword(String password) =>
    sha256.convert(utf8.encode('iuran-sampah-demo::$password')).toString();

String rupiah(int value) {
  final s = value.toString();
  final buf = StringBuffer('Rp ');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return buf.toString();
}

/// Penyimpanan lokal seluruh data demo sebagai JSON di SharedPreferences
/// (Android: SharedPreferences, web: localStorage browser).
/// Data TIDAK tersinkron antarperangkat/browser.
class AppStore extends ChangeNotifier {
  static const _dataKey = 'iuran_sampah_data_v1';
  static const _sessionKey = 'iuran_sampah_session_user_id';

  List<UserAccount> users = [];
  List<Warga> wargaList = [];
  List<Tagihan> tagihanList = [];
  List<Pembayaran> pembayaranList = [];
  List<PaymentSetting> paymentSettings = [];
  List<ActivityLog> logs = [];

  UserAccount? currentUser;
  bool loaded = false;

  int _nextId(List<int> ids) =>
      ids.isEmpty ? 1 : ids.reduce((a, b) => a > b ? a : b) + 1;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_dataKey);
    if (raw == null) {
      _seed();
      await _save();
    } else {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      users = [for (final e in j['users'] as List) UserAccount.fromJson(e)];
      wargaList = [for (final e in j['warga'] as List) Warga.fromJson(e)];
      tagihanList = [for (final e in j['tagihan'] as List) Tagihan.fromJson(e)];
      pembayaranList = [
        for (final e in j['pembayaran'] as List) Pembayaran.fromJson(e),
      ];
      paymentSettings = [
        for (final e in j['paymentSettings'] as List)
          PaymentSetting.fromJson(e),
      ];
      logs = [for (final e in j['logs'] as List) ActivityLog.fromJson(e)];
    }
    final sessionId = prefs.getInt(_sessionKey);
    if (sessionId != null) {
      for (final u in users) {
        if (u.id == sessionId) currentUser = u;
      }
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _dataKey,
      jsonEncode({
        'users': [for (final e in users) e.toJson()],
        'warga': [for (final e in wargaList) e.toJson()],
        'tagihan': [for (final e in tagihanList) e.toJson()],
        'pembayaran': [for (final e in pembayaranList) e.toJson()],
        'paymentSettings': [for (final e in paymentSettings) e.toJson()],
        'logs': [for (final e in logs) e.toJson()],
      }),
    );
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  void log(String aksi, String deskripsi) {
    logs.insert(
      0,
      ActivityLog(
        id: _nextId([for (final e in logs) e.id]),
        userName: currentUser?.name ?? 'Sistem',
        aksi: aksi,
        deskripsi: deskripsi,
        waktu: DateTime.now().toIso8601String(),
      ),
    );
  }

  // ---------- Auth ----------
  String? login(String email, String password, Role expectedRole) {
    for (final u in users) {
      if (u.email.toLowerCase() == email.trim().toLowerCase() &&
          u.passwordHash == hashPassword(password)) {
        if (u.role != expectedRole) {
          return expectedRole == Role.admin
              ? 'Akun ini bukan akun admin. Gunakan layar Login Warga.'
              : 'Akun ini bukan akun warga. Gunakan layar Login Admin.';
        }
        currentUser = u;
        log('login', '${u.name} masuk sebagai ${u.role.name}');
        SharedPreferences.getInstance().then(
          (p) => p.setInt(_sessionKey, u.id),
        );
        _changed();
        return null;
      }
    }
    return 'Email atau password salah.';
  }

  String? registerWarga({
    required String nama,
    required String email,
    required String password,
    required String alamat,
    required String noHp,
  }) {
    if (users.any((u) => u.email.toLowerCase() == email.trim().toLowerCase())) {
      return 'Email sudah terdaftar.';
    }
    final userId = _nextId([for (final e in users) e.id]);
    final wargaId = _nextId([for (final e in wargaList) e.id]);
    users.add(
      UserAccount(
        id: userId,
        name: nama,
        email: email.trim(),
        passwordHash: hashPassword(password),
        role: Role.warga,
        wargaId: wargaId,
      ),
    );
    wargaList.add(
      Warga(
        id: wargaId,
        userId: userId,
        nama: nama,
        alamat: alamat,
        noHp: noHp,
      ),
    );
    log('daftar', 'Warga baru mendaftar: $nama');
    _changed();
    return null;
  }

  Future<void> logout() async {
    if (currentUser != null) log('logout', '${currentUser!.name} keluar');
    currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _changed();
  }

  Warga? get currentWarga {
    final id = currentUser?.wargaId;
    if (id == null) return null;
    for (final w in wargaList) {
      if (w.id == id) return w;
    }
    return null;
  }

  // ---------- Lookup ----------
  Warga? wargaById(int id) {
    for (final w in wargaList) {
      if (w.id == id) return w;
    }
    return null;
  }

  Tagihan? tagihanById(int id) {
    for (final t in tagihanList) {
      if (t.id == id) return t;
    }
    return null;
  }

  // ---------- Warga & User (admin) ----------
  String? saveWarga({
    int? id,
    required String nama,
    required String alamat,
    required String noHp,
    String? email,
    String? password,
  }) {
    if (id == null) {
      if (email == null || password == null) {
        return 'Email dan password wajib diisi.';
      }
      if (users.any(
        (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
      )) {
        return 'Email sudah dipakai.';
      }
      final userId = _nextId([for (final e in users) e.id]);
      final wargaId = _nextId([for (final e in wargaList) e.id]);
      users.add(
        UserAccount(
          id: userId,
          name: nama,
          email: email.trim(),
          passwordHash: hashPassword(password),
          role: Role.warga,
          wargaId: wargaId,
        ),
      );
      wargaList.add(
        Warga(
          id: wargaId,
          userId: userId,
          nama: nama,
          alamat: alamat,
          noHp: noHp,
        ),
      );
      log('tambah', 'Admin menambah warga $nama');
    } else {
      final w = wargaById(id)!;
      w.nama = nama;
      w.alamat = alamat;
      w.noHp = noHp;
      for (final u in users) {
        if (u.id == w.userId) u.name = nama;
      }
      log('ubah', 'Admin mengubah data warga $nama');
    }
    _changed();
    return null;
  }

  void deleteWarga(int id) {
    final w = wargaById(id);
    if (w == null) return;
    wargaList.removeWhere((e) => e.id == id);
    users.removeWhere((e) => e.id == w.userId);
    pembayaranList.removeWhere((e) => e.wargaId == id);
    log('hapus', 'Admin menghapus warga ${w.nama}');
    _changed();
  }

  String? saveUser({
    int? id,
    required String name,
    required String email,
    required Role role,
    String? password,
  }) {
    if (users.any(
      (u) => u.id != id && u.email.toLowerCase() == email.trim().toLowerCase(),
    )) {
      return 'Email sudah dipakai.';
    }
    if (id == null) {
      if (password == null || password.isEmpty) return 'Password wajib diisi.';
      users.add(
        UserAccount(
          id: _nextId([for (final e in users) e.id]),
          name: name,
          email: email.trim(),
          passwordHash: hashPassword(password),
          role: role,
        ),
      );
      log('tambah', 'Admin membuat akun $name (${role.name})');
    } else {
      final u = users.firstWhere((e) => e.id == id);
      u.name = name;
      u.email = email.trim();
      u.role = role;
      if (password != null && password.isNotEmpty) {
        u.passwordHash = hashPassword(password);
      }
      log('ubah', 'Admin mengubah akun $name');
    }
    _changed();
    return null;
  }

  String? deleteUser(int id) {
    if (currentUser?.id == id) {
      return 'Akun yang sedang dipakai tidak bisa dihapus.';
    }
    final u = users.firstWhere((e) => e.id == id);
    users.removeWhere((e) => e.id == id);
    if (u.wargaId != null) {
      wargaList.removeWhere((e) => e.id == u.wargaId);
      pembayaranList.removeWhere((e) => e.wargaId == u.wargaId);
    }
    log('hapus', 'Admin menghapus akun ${u.name}');
    _changed();
    return null;
  }

  // ---------- Tagihan ----------
  String? saveTagihan({
    int? id,
    required int bulan,
    required int tahun,
    required int jumlah,
  }) {
    if (tagihanList.any(
      (t) => t.id != id && t.bulan == bulan && t.tahun == tahun,
    )) {
      return 'Tagihan periode ini sudah ada.';
    }
    if (id == null) {
      tagihanList.add(
        Tagihan(
          id: _nextId([for (final e in tagihanList) e.id]),
          bulan: bulan,
          tahun: tahun,
          jumlahIuran: jumlah,
        ),
      );
      log('tambah', 'Admin membuat tagihan ${Tagihan.namaBulan[bulan]} $tahun');
    } else {
      final t = tagihanById(id)!;
      t.bulan = bulan;
      t.tahun = tahun;
      t.jumlahIuran = jumlah;
      log('ubah', 'Admin mengubah tagihan ${t.label}');
    }
    tagihanList.sort(
      (a, b) => (b.tahun * 100 + b.bulan).compareTo(a.tahun * 100 + a.bulan),
    );
    _changed();
    return null;
  }

  void deleteTagihan(int id) {
    final t = tagihanById(id);
    tagihanList.removeWhere((e) => e.id == id);
    pembayaranList.removeWhere((e) => e.tagihanId == id);
    log('hapus', 'Admin menghapus tagihan ${t?.label ?? id}');
    _changed();
  }

  // ---------- Pembayaran ----------
  String? savePembayaran({
    int? id,
    required int wargaId,
    required int tagihanId,
    required int jumlahBayar,
    required StatusPembayaran status,
    String? metode,
    String? channel,
  }) {
    if (pembayaranList.any(
      (p) => p.id != id && p.wargaId == wargaId && p.tagihanId == tagihanId,
    )) {
      return 'Catatan pembayaran warga ini untuk periode tersebut sudah ada.';
    }
    if (id == null) {
      pembayaranList.add(
        Pembayaran(
          id: _nextId([for (final e in pembayaranList) e.id]),
          wargaId: wargaId,
          tagihanId: tagihanId,
          jumlahBayar: jumlahBayar,
          status: status,
          metode: metode,
          channel: channel,
          tanggalBayar: status == StatusPembayaran.lunas
              ? DateTime.now().toIso8601String()
              : null,
        ),
      );
      log(
        'tambah',
        'Admin membuat catatan pembayaran ${wargaById(wargaId)?.nama} (${status.label})',
      );
    } else {
      final p = pembayaranList.firstWhere((e) => e.id == id);
      p.wargaId = wargaId;
      p.tagihanId = tagihanId;
      p.jumlahBayar = jumlahBayar;
      p.status = status;
      p.metode = metode;
      p.channel = channel;
      log('ubah', 'Admin mengubah pembayaran ${wargaById(wargaId)?.nama}');
    }
    _changed();
    return null;
  }

  void deletePembayaran(int id) {
    pembayaranList.removeWhere((e) => e.id == id);
    log('hapus', 'Admin menghapus catatan pembayaran #$id');
    _changed();
  }

  /// Warga mengunggah bukti. Status menjadi menunggu verifikasi;
  /// ini BUKAN konfirmasi pembayaran sungguhan.
  void uploadBukti(
    int pembayaranId, {
    required int nominal,
    required String metode,
    String? channel,
    String? buktiBase64,
  }) {
    final p = pembayaranList.firstWhere((e) => e.id == pembayaranId);
    p.jumlahBayar = nominal;
    p.metode = metode;
    p.channel = channel;
    if (buktiBase64 != null) p.buktiBase64 = buktiBase64;
    p.status = StatusPembayaran.menungguVerifikasi;
    p.catatan = null;
    log(
      'upload_bukti',
      '${wargaById(p.wargaId)?.nama} mengunggah bukti ${tagihanById(p.tagihanId)?.label}',
    );
    _changed();
  }

  void verifikasi(int pembayaranId, {required bool setujui, String? catatan}) {
    final p = pembayaranList.firstWhere((e) => e.id == pembayaranId);
    p.status = setujui ? StatusPembayaran.lunas : StatusPembayaran.ditolak;
    p.catatan = catatan;
    if (setujui) p.tanggalBayar = DateTime.now().toIso8601String();
    log(
      setujui ? 'verifikasi_setujui' : 'verifikasi_tolak',
      'Admin ${setujui ? 'menyetujui' : 'menolak'} pembayaran ${wargaById(p.wargaId)?.nama} ${tagihanById(p.tagihanId)?.label}',
    );
    _changed();
  }

  // ---------- Pengaturan pembayaran ----------
  void savePaymentSetting({
    int? id,
    required String type,
    required String providerName,
    String? accountNumber,
    String? accountName,
    required bool isActive,
  }) {
    if (id == null) {
      paymentSettings.add(
        PaymentSetting(
          id: _nextId([for (final e in paymentSettings) e.id]),
          type: type,
          providerName: providerName,
          accountNumber: accountNumber,
          accountName: accountName,
          isActive: isActive,
        ),
      );
      log('tambah', 'Admin menambah metode pembayaran $providerName');
    } else {
      final s = paymentSettings.firstWhere((e) => e.id == id);
      s.type = type;
      s.providerName = providerName;
      s.accountNumber = accountNumber;
      s.accountName = accountName;
      s.isActive = isActive;
      log('ubah', 'Admin mengubah metode pembayaran $providerName');
    }
    _changed();
  }

  void togglePaymentSetting(int id) {
    final s = paymentSettings.firstWhere((e) => e.id == id);
    s.isActive = !s.isActive;
    log(
      'ubah',
      'Metode ${s.providerName} ${s.isActive ? 'diaktifkan' : 'dinonaktifkan'}',
    );
    _changed();
  }

  void deletePaymentSetting(int id) {
    paymentSettings.removeWhere((e) => e.id == id);
    log('hapus', 'Admin menghapus metode pembayaran #$id');
    _changed();
  }

  Future<void> resetDemo() async {
    _seed();
    currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _changed();
  }

  // ---------- Data simulasi awal ----------
  void _seed() {
    users = [
      UserAccount(
        id: 1,
        name: 'Admin Desa',
        email: 'admin@desa.id',
        passwordHash: hashPassword('admin123'),
        role: Role.admin,
      ),
    ];
    final namaWarga = [
      (
        'Budi Santoso',
        'budi@warga.id',
        'Dusun Krajan RT 01/RW 01',
        '081234567801',
      ),
      (
        'Siti Rahayu',
        'siti@warga.id',
        'Dusun Krajan RT 02/RW 01',
        '081234567802',
      ),
      (
        'Ahmad Fauzi',
        'ahmad@warga.id',
        'Dusun Sukamaju RT 01/RW 02',
        '081234567803',
      ),
      (
        'Dewi Lestari',
        'dewi@warga.id',
        'Dusun Sukamaju RT 03/RW 02',
        '081234567804',
      ),
      (
        'Hendra Gunawan',
        'hendra@warga.id',
        'Dusun Margamukti RT 01/RW 03',
        '081234567805',
      ),
    ];
    wargaList = [];
    for (var i = 0; i < namaWarga.length; i++) {
      final (nama, email, alamat, hp) = namaWarga[i];
      users.add(
        UserAccount(
          id: i + 2,
          name: nama,
          email: email,
          passwordHash: hashPassword('warga123'),
          role: Role.warga,
          wargaId: i + 1,
        ),
      );
      wargaList.add(
        Warga(id: i + 1, userId: i + 2, nama: nama, alamat: alamat, noHp: hp),
      );
    }
    tagihanList = [
      for (var b = 1; b <= 6; b++)
        Tagihan(id: b, bulan: b, tahun: 2026, jumlahIuran: 15000),
    ];
    pembayaranList = [];
    var pid = 1;
    for (final w in wargaList) {
      for (final t in tagihanList) {
        // Pola status simulasi yang tetap (bukan acak) agar demo konsisten.
        final kunci = (w.id * 7 + t.id * 3) % 10;
        final status = kunci < 5
            ? StatusPembayaran.lunas
            : kunci < 7
            ? StatusPembayaran.belumLunas
            : kunci < 9
            ? StatusPembayaran.menungguVerifikasi
            : StatusPembayaran.ditolak;
        pembayaranList.add(
          Pembayaran(
            id: pid++,
            wargaId: w.id,
            tagihanId: t.id,
            jumlahBayar: t.jumlahIuran,
            status: status,
            metode: status == StatusPembayaran.belumLunas ? null : 'qris',
            channel: status == StatusPembayaran.belumLunas
                ? null
                : 'QRIS Statis (Simulasi)',
            tanggalBayar: status == StatusPembayaran.lunas
                ? '2026-0${t.bulan}-10T09:00:00'
                : null,
          ),
        );
      }
    }
    paymentSettings = [
      PaymentSetting(
        id: 1,
        type: 'qris',
        providerName: 'QRIS Statis (Simulasi)',
        accountName: 'Bendahara Desa Margamukti',
      ),
      PaymentSetting(
        id: 2,
        type: 'bank',
        providerName: 'BRI',
        accountNumber: '1234567890',
        accountName: 'Bendahara Desa Margamukti',
      ),
      PaymentSetting(
        id: 3,
        type: 'ewallet',
        providerName: 'DANA',
        accountNumber: '081234567890',
        accountName: 'Bendahara Desa Margamukti',
      ),
    ];
    logs = [
      ActivityLog(
        id: 1,
        userName: 'Sistem',
        aksi: 'seed',
        deskripsi: 'Data simulasi awal dimuat (bukan data produksi)',
        waktu: DateTime.now().toIso8601String(),
      ),
    ];
  }
}
