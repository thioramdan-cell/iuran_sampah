# Anggota 1 — Fondasi, Autentikasi, Kerangka, Log Aktivitas

## Fitur tanggung jawab
- Struktur proyek dan tema
- Model data dan penyimpanan lokal (SharedPreferences JSON)
- Login Admin, Login Warga, Daftar Warga
- Shell sidebar web + drawer mobile
- Log Aktivitas

## File tanggung jawab (lokasi final di proyek)
- `lib/main.dart`
- `lib/core/models.dart`
- `lib/core/store.dart`
- `lib/core/theme.dart`
- `lib/core/widgets.dart`
- `lib/features/auth/auth_pages.dart`
- `lib/features/shell/app_shell.dart`
- `lib/features/log_aktivitas/log_page.dart`
- `pubspec.yaml`

Salinan file-file ini juga ada di folder `kontribusi/anggota-1/` pada paket, lengkap dengan `PETA-FILE.md`. Salin hanya file bagianmu ke lokasi final di atas, jangan menimpa file anggota lain.

## Urutan pekerjaan
1. `git pull` di `main`, buat branch fiturmu (lihat `docs/github.md`).
2. Kerjakan/salin file tanggung jawabmu satu fitur dalam satu commit kecil.
3. Jalankan `flutter analyze` dan uji layar bagianmu di Android dan web.
4. Push dan buat Pull Request; minta review minimal satu anggota lain.
5. Setelah merge, beri tahu kelompok agar yang lain `git pull`.

## Contoh pesan commit
- `feat: struktur awal flutter dan tema`
- `feat: model data dan penyimpanan lokal`
- `feat(auth): login admin warga dan daftar warga`
- `feat: shell sidebar dan drawer`
- `feat(admin): log aktivitas`

## Ketergantungan
Selesai dan merge ke main lebih dulu; anggota lain bergantung pada AppStore dan tema.
