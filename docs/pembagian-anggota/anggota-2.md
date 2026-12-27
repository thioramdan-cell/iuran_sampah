# Anggota 2 — Admin: Dashboard, Data Warga, Tagihan, Kelola User

## Fitur tanggung jawab
- Dashboard admin dan statistik
- CRUD data warga (termasuk akun login warga)
- CRUD tagihan per periode
- Kelola user termasuk membuat akun admin

## File tanggung jawab (lokasi final di proyek)
- `lib/features/admin_dashboard/dashboard_page.dart`
- `lib/features/admin_master/master_pages.dart`

Salinan file-file ini juga ada di folder `kontribusi/anggota-2/` pada paket, lengkap dengan `PETA-FILE.md`. Salin hanya file bagianmu ke lokasi final di atas, jangan menimpa file anggota lain.

## Urutan pekerjaan
1. `git pull` di `main`, buat branch fiturmu (lihat `docs/github.md`).
2. Kerjakan/salin file tanggung jawabmu satu fitur dalam satu commit kecil.
3. Jalankan `flutter analyze` dan uji layar bagianmu di Android dan web.
4. Push dan buat Pull Request; minta review minimal satu anggota lain.
5. Setelah merge, beri tahu kelompok agar yang lain `git pull`.

## Contoh pesan commit
- `feat(admin): dashboard dan statistik`
- `feat(admin): daftar dan form data warga`
- `feat(admin): kelola tagihan periode`
- `feat(admin): kelola user`

## Ketergantungan
Memakai AppStore dari Anggota 1; data warga/tagihan dipakai Anggota 3 dan 4.
