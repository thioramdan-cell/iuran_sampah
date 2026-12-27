# Anggota 4 — Warga dan Laporan

## Fitur tanggung jawab
- Dashboard warga
- Tagihan Saya dan detail tagihan
- QRIS statis simulasi, isi nominal, unggah bukti
- Riwayat pembayaran
- Laporan admin dan salin rekap CSV

## File tanggung jawab (lokasi final di proyek)
- `lib/features/warga/warga_pages.dart`
- `lib/features/laporan/laporan_page.dart`

Salinan file-file ini juga ada di folder `kontribusi/anggota-4/` pada paket, lengkap dengan `PETA-FILE.md`. Salin hanya file bagianmu ke lokasi final di atas, jangan menimpa file anggota lain.

## Urutan pekerjaan
1. `git pull` di `main`, buat branch fiturmu (lihat `docs/github.md`).
2. Kerjakan/salin file tanggung jawabmu satu fitur dalam satu commit kecil.
3. Jalankan `flutter analyze` dan uji layar bagianmu di Android dan web.
4. Push dan buat Pull Request; minta review minimal satu anggota lain.
5. Setelah merge, beri tahu kelompok agar yang lain `git pull`.

## Contoh pesan commit
- `feat(warga): dashboard dan tagihan saya`
- `feat(warga): qris statis simulasi dan unggah bukti`
- `feat(warga): riwayat pembayaran`
- `feat(admin): laporan dan rekap csv`

## Ketergantungan
Memakai AppStore Anggota 1; hasil unggah bukti diverifikasi lewat fitur Anggota 3.
