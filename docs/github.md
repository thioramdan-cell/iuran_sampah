# Langkah GitHub untuk Kelompok

Satu repositori kelompok. Setiap anggota commit sendiri dari akun GitHub masing-masing, hanya untuk file bagiannya (lihat docs/pembagian-anggota/).

## Awal (sekali)
1. Ketua membuat repository GitHub, lalu mengundang 3 anggota lain sebagai collaborator.
2. Setiap anggota clone: `git clone <url-repo>` lalu masuk folder proyek dan jalankan `flutter pub get`.

## Setiap mengerjakan bagianmu
1. Ambil terbaru: `git checkout main` lalu `git pull`.
2. Buat branch fiturmu: `git checkout -b feature/<nama-fitur>` (contoh `feature/admin-master`).
3. Salin file dari folder `kontribusi/anggota-<nomormu>/` ke lokasi final sesuai `PETA-FILE.md`, atau kerjakan langsung file tanggung jawabmu.
4. Periksa perubahan: `git status` dan `git diff`. Pastikan hanya file bagianmu yang berubah.
5. Commit kecil dan jelas: `git add <file-bagianmu>` lalu `git commit -m "feat(admin): daftar data warga"`.
6. Push: `git push -u origin feature/<nama-fitur>`.
7. Di GitHub buat Pull Request ke `main`, tulis ringkasan dan cara mengujinya.
8. Minimal satu anggota lain meninjau (review), memberi komentar atau approve.
9. Setelah disetujui dan tidak konflik, merge Pull Request, lalu hapus branch fitur.
10. Anggota lain menjalankan `git pull` di `main` sebelum melanjutkan pekerjaannya.

## Aturan bersama
- `main` harus selalu bisa dijalankan.
- Jangan commit `build/`, `.dart_tool/`, file hasil generate, atau data pribadi.
- File bersama (`lib/main.dart`, `lib/core/`, `lib/features/shell/`, `pubspec.yaml`) hanya diubah Anggota 1; anggota lain mengusulkan lewat Pull Request terpisah dan memberi tahu kelompok.
- Jika konflik: perbarui branch dengan `git pull origin main`, selesaikan konflik hanya pada file bagianmu, uji lagi, lalu push.
