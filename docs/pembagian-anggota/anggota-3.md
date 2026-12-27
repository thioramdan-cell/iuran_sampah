# Anggota 3 — Admin: Pembayaran, Verifikasi, Pengaturan Pembayaran

## Fitur tanggung jawab
- Data pembayaran dan filter status
- Tambah/ubah catatan pembayaran manual
- Verifikasi bukti: setujui atau tolak dengan catatan
- Pengaturan pembayaran QRIS statis/bank/e-wallet

## File tanggung jawab (lokasi final di proyek)
- `lib/features/admin_pembayaran/pembayaran_pages.dart`

Salinan file-file ini juga ada di folder `kontribusi/anggota-3/` pada paket, lengkap dengan `PETA-FILE.md`. Salin hanya file bagianmu ke lokasi final di atas, jangan menimpa file anggota lain.

## Urutan pekerjaan
1. `git pull` di `main`, buat branch fiturmu (lihat `docs/github.md`).
2. Kerjakan/salin file tanggung jawabmu satu fitur dalam satu commit kecil.
3. Jalankan `flutter analyze` dan uji layar bagianmu di Android dan web.
4. Push dan buat Pull Request; minta review minimal satu anggota lain.
5. Setelah merge, beri tahu kelompok agar yang lain `git pull`.

## Contoh pesan commit
- `feat(admin): daftar pembayaran dan filter`
- `feat(admin): verifikasi pembayaran`
- `feat(admin): pengaturan pembayaran`

## Ketergantungan
Memakai data warga/tagihan Anggota 2 dan bukti unggahan Anggota 4 untuk uji alur penuh.
