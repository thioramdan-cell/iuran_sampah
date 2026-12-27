/// Model data aplikasi Iuran Sampah Desa (mode simulasi, penyimpanan lokal).
library;

enum Role { admin, warga }

enum StatusPembayaran { belumLunas, menungguVerifikasi, lunas, ditolak }

extension StatusPembayaranX on StatusPembayaran {
  String get label => switch (this) {
    StatusPembayaran.belumLunas => 'Belum Lunas',
    StatusPembayaran.menungguVerifikasi => 'Menunggu Verifikasi',
    StatusPembayaran.lunas => 'Lunas',
    StatusPembayaran.ditolak => 'Ditolak',
  };
  String get key => name;
  static StatusPembayaran fromKey(String k) =>
      StatusPembayaran.values.firstWhere(
        (e) => e.name == k,
        orElse: () => StatusPembayaran.belumLunas,
      );
}

class UserAccount {
  UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.role,
    this.wargaId,
  });
  int id;
  String name;
  String email;
  String passwordHash;
  Role role;
  int? wargaId;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'passwordHash': passwordHash,
    'role': role.name,
    'wargaId': wargaId,
  };
  factory UserAccount.fromJson(Map<String, dynamic> j) => UserAccount(
    id: j['id'] as int,
    name: j['name'] as String,
    email: j['email'] as String,
    passwordHash: j['passwordHash'] as String,
    role: Role.values.firstWhere((e) => e.name == j['role']),
    wargaId: j['wargaId'] as int?,
  );
}

class Warga {
  Warga({
    required this.id,
    required this.userId,
    required this.nama,
    required this.alamat,
    required this.noHp,
  });
  int id;
  int userId;
  String nama;
  String alamat;
  String noHp;

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'nama': nama,
    'alamat': alamat,
    'noHp': noHp,
  };
  factory Warga.fromJson(Map<String, dynamic> j) => Warga(
    id: j['id'] as int,
    userId: j['userId'] as int,
    nama: j['nama'] as String,
    alamat: j['alamat'] as String,
    noHp: j['noHp'] as String,
  );
}

class Tagihan {
  Tagihan({
    required this.id,
    required this.bulan,
    required this.tahun,
    required this.jumlahIuran,
  });
  int id;
  int bulan;
  int tahun;
  int jumlahIuran;

  static const namaBulan = [
    '',
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  String get label => '${namaBulan[bulan]} $tahun';

  Map<String, dynamic> toJson() => {
    'id': id,
    'bulan': bulan,
    'tahun': tahun,
    'jumlahIuran': jumlahIuran,
  };
  factory Tagihan.fromJson(Map<String, dynamic> j) => Tagihan(
    id: j['id'] as int,
    bulan: j['bulan'] as int,
    tahun: j['tahun'] as int,
    jumlahIuran: j['jumlahIuran'] as int,
  );
}

class Pembayaran {
  Pembayaran({
    required this.id,
    required this.wargaId,
    required this.tagihanId,
    required this.jumlahBayar,
    required this.status,
    this.tanggalBayar,
    this.metode,
    this.channel,
    this.buktiBase64,
    this.catatan,
  });
  int id;
  int wargaId;
  int tagihanId;
  int jumlahBayar;
  StatusPembayaran status;
  String? tanggalBayar;
  String? metode;
  String? channel;
  String? buktiBase64;
  String? catatan;

  Map<String, dynamic> toJson() => {
    'id': id,
    'wargaId': wargaId,
    'tagihanId': tagihanId,
    'jumlahBayar': jumlahBayar,
    'status': status.key,
    'tanggalBayar': tanggalBayar,
    'metode': metode,
    'channel': channel,
    'buktiBase64': buktiBase64,
    'catatan': catatan,
  };
  factory Pembayaran.fromJson(Map<String, dynamic> j) => Pembayaran(
    id: j['id'] as int,
    wargaId: j['wargaId'] as int,
    tagihanId: j['tagihanId'] as int,
    jumlahBayar: j['jumlahBayar'] as int,
    status: StatusPembayaranX.fromKey(j['status'] as String),
    tanggalBayar: j['tanggalBayar'] as String?,
    metode: j['metode'] as String?,
    channel: j['channel'] as String?,
    buktiBase64: j['buktiBase64'] as String?,
    catatan: j['catatan'] as String?,
  );
}

class PaymentSetting {
  PaymentSetting({
    required this.id,
    required this.type,
    required this.providerName,
    this.accountNumber,
    this.accountName,
    this.isActive = true,
  });
  int id;
  String type; // bank | ewallet | qris
  String providerName;
  String? accountNumber;
  String? accountName;
  bool isActive;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'providerName': providerName,
    'accountNumber': accountNumber,
    'accountName': accountName,
    'isActive': isActive,
  };
  factory PaymentSetting.fromJson(Map<String, dynamic> j) => PaymentSetting(
    id: j['id'] as int,
    type: j['type'] as String,
    providerName: j['providerName'] as String,
    accountNumber: j['accountNumber'] as String?,
    accountName: j['accountName'] as String?,
    isActive: j['isActive'] as bool? ?? true,
  );
}

class ActivityLog {
  ActivityLog({
    required this.id,
    required this.userName,
    required this.aksi,
    required this.deskripsi,
    required this.waktu,
  });
  int id;
  String userName;
  String aksi;
  String deskripsi;
  String waktu;

  Map<String, dynamic> toJson() => {
    'id': id,
    'userName': userName,
    'aksi': aksi,
    'deskripsi': deskripsi,
    'waktu': waktu,
  };
  factory ActivityLog.fromJson(Map<String, dynamic> j) => ActivityLog(
    id: j['id'] as int,
    userName: j['userName'] as String,
    aksi: j['aksi'] as String,
    deskripsi: j['deskripsi'] as String,
    waktu: j['waktu'] as String,
  );
}
