# Iuran Sampah Desa — Aplikasi Flutter (Simulasi)

Aplikasi Flutter untuk tugas Pemrograman Multiple Platform: pengelolaan iuran
sampah desa untuk admin/bendahara dan warga, berjalan di **Android dan web**
dari satu proyek. Tampilan mengikuti pola Figma (sidebar biru di web,
top bar + drawer di mobile). Nama font dan kode warna persis Figma belum
dapat dipastikan, jadi tema memakai sans-serif bawaan dan biru dominan.

## Penting: mode simulasi, tanpa backend

- Tidak ada Laravel/backend/payment gateway/webhook.
- Data demo tersimpan **lokal** sebagai JSON di SharedPreferences
  (Android) / localStorage (browser web).
- Data Android dan web **tidak tersinkron**: masing-masing platform dan
  browser punya salinannya sendiri. Alur admin–warga berjalan dalam satu
  aplikasi yang sama dengan berganti akun (logout/login).
- QR yang ditampilkan adalah **QRIS statis simulasi**, bukan QRIS sungguhan
  dan tidak memproses pembayaran. Warga mengisi nominal dan mengunggah
  bukti; admin memeriksa bukti dan mengubah status secara manual.
  Status "menunggu verifikasi" bukan konfirmasi pembayaran sungguhan.
- Menghapus data aplikasi/cache browser akan mengembalikan data ke data
  simulasi awal.

## Akun demo

| Role | Email | Password |
|---|---|---|
| Admin | admin@desa.id | admin123 |
| Warga | budi@warga.id | warga123 |

Warga demo lain: siti@, ahmad@, dewi@, hendra@warga.id (password sama).
Pendaftaran mandiri hanya untuk warga; akun admin dibuat admin melalui
Kelola User.

## Menjalankan

Prasyarat: Flutter SDK stabil dan Android Studio (untuk Android).

```bash
flutter pub get
flutter run                 # perangkat/emulator Android terpilih
flutter run -d chrome       # web
flutter build apk           # APK rilis
flutter build web           # hasil web di build/web
```

Di Android Studio: buka folder proyek ini, tunggu `pub get`, pilih
perangkat/emulator, lalu Run. Untuk web pilih target Chrome pada daftar
perangkat. Panduan rinci ada di `docs/panduan-menjalankan.md`.

## Struktur

```text
lib/
  main.dart                 # titik masuk + pengarahan login/role
  core/                     # model, penyimpanan lokal, tema, widget bersama
  features/
    auth/                   # Login Admin, Login Warga, Daftar Warga
    shell/                  # sidebar (web) + drawer (mobile)
    admin_dashboard/
    admin_master/           # Data Warga, Tagihan, Kelola User
    admin_pembayaran/       # Data Pembayaran, Verifikasi, Pengaturan
    warga/                  # Dashboard, Tagihan Saya, detail QRIS, Riwayat
    laporan/
    log_aktivitas/
docs/                       # panduan, GitHub, pembagian anggota
```

Pembagian kerja dan peta file per anggota ada di
`docs/pembagian-anggota/`. Langkah GitHub ada di `docs/github.md`.
Setiap anggota commit sendiri dari akun GitHub masing-masing.
