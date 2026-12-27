# Panduan Menjalankan Aplikasi

## Prasyarat
- Flutter SDK (stabil) terpasang dan `flutter doctor` tidak menunjukkan error untuk target yang dipakai.
- Android Studio untuk emulator/perangkat Android; Chrome untuk web.

## Android Studio
1. Buka Android Studio, pilih Open, arahkan ke folder proyek `iuran_sampah`.
2. Tunggu proses `flutter pub get` selesai (atau jalankan manual di terminal).
3. Nyalakan emulator atau sambungkan HP dengan USB debugging.
4. Pilih perangkat pada daftar target, lalu klik Run.
5. Login demo admin `admin@desa.id` / `admin123` atau warga `budi@warga.id` / `warga123`.

## Web
1. Di terminal folder proyek jalankan `flutter run -d chrome`, atau pilih target Chrome di Android Studio lalu Run.
2. Untuk hasil akhir jalankan `flutter build web`, unggah isi `build/web` ke hosting statis.

## APK
Jalankan `flutter build apk`. Hasilnya di `build/app/outputs/flutter-apk/app-release.apk`.

## Catatan data simulasi
Data tersimpan lokal di perangkat/browser dan tidak tersinkron antara Android dan web. Demo alur admin-warga dilakukan dalam aplikasi yang sama dengan berganti akun. Menghapus data aplikasi atau cache browser mengembalikan data simulasi awal.
