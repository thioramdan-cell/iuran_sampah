# Iuran Sampah Desa

Aplikasi multiplatform berbasis Flutter untuk membantu pengelolaan iuran sampah desa. Aplikasi menyediakan alur untuk admin/bendahara dan warga, serta dirancang untuk dijalankan pada Android dan web dari satu basis kode.

## Fitur

- Login terpisah untuk admin dan warga, serta pendaftaran warga.
- Dashboard dan pengelolaan data warga, tagihan, pembayaran, dan pengguna.
- Pengaturan informasi pembayaran dan verifikasi bukti pembayaran oleh admin.
- Warga dapat melihat tagihan dan riwayat pembayaran, serta mengirim bukti pembayaran.
- Laporan dan log aktivitas.
- Antarmuka menyesuaikan ukuran layar: sidebar pada layar lebar dan top bar dengan drawer pada layar kecil.

## Batasan mode demo

Aplikasi ini menggunakan data simulasi yang disimpan secara lokal. Aplikasi tidak terhubung ke backend, Laravel, atau payment gateway.

- Data Android dan web tersimpan terpisah pada perangkat atau browser masing-masing; data tidak tersinkron antarperangkat.
- QR yang ditampilkan merupakan QRIS statis simulasi. QR tersebut tidak memproses pembayaran sungguhan dan tidak mengonfirmasi transaksi secara otomatis.
- Warga mengisi nominal dan mengirim bukti pembayaran. Admin memeriksa bukti dan memperbarui status secara manual.
- Menghapus data aplikasi atau penyimpanan situs browser dapat mengembalikan data ke kondisi simulasi awal.

## Persyaratan

- Flutter SDK stable yang sesuai dengan batas versi pada `pubspec.yaml`.
- Android Studio dan Android SDK untuk menjalankan aplikasi Android.
- Google Chrome untuk menjalankan aplikasi web secara lokal.

Pastikan Flutter terpasang dengan benar menggunakan:

```bash
flutter doctor
```

## Menyiapkan dan menjalankan

Jalankan perintah dari direktori proyek yang berisi `pubspec.yaml`:

```bash
flutter pub get
flutter run
```

Untuk menjalankan versi web di Chrome:

```bash
flutter run -d chrome
```

Untuk membuat hasil build:

```bash
flutter build apk
flutter build web
```

Hasil build web tersedia di `build/web`. Untuk langkah konfigurasi dan menjalankan melalui Android Studio, lihat `docs/panduan-menjalankan.md`.

## Struktur proyek

```text
lib/
  main.dart
  core/                   # Model, penyimpanan lokal, tema, dan widget bersama
  features/
    auth/                 # Login dan pendaftaran warga
    shell/                # Navigasi aplikasi
    admin_dashboard/      # Dashboard admin
    admin_master/         # Data warga, tagihan, dan kelola pengguna
    admin_pembayaran/     # Pembayaran, verifikasi, dan pengaturan pembayaran
    warga/                # Dashboard, tagihan, QR simulasi, dan riwayat warga
    laporan/              # Laporan
    log_aktivitas/        # Log aktivitas
```

## Catatan keamanan dan penggunaan

Data dan akun dalam aplikasi ini ditujukan untuk demonstrasi lokal. Jangan gunakan data pribadi atau informasi pembayaran sungguhan. Jangan menambahkan kata sandi, token, kunci API, atau kredensial rahasia ke repository.
