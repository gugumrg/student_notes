# Student Notes

Aplikasi pendamping belajar berbasis Flutter untuk mengatur catatan, tugas, checklist, jadwal kelas, dan kalender dalam satu tempat.

## Fitur

- **Beranda ringkas** dengan pintasan ke seluruh area belajar.
- **Catatan**: tambah, edit, hapus, pencarian judul/isi, dan pemulihan setelah penghapusan.
- **Tugas**: simpan tugas bersama deskripsi serta tenggat dan pengingat lokal.
- **Checklist**: daftar pekerjaan yang dapat ditandai selesai.
- **Jadwal kelas**: pengelompokan jadwal berdasarkan hari.
- **Kalender**: tampilan kalender bulanan.
- **Penyimpanan lokal** untuk data yang dikelola oleh fitur saat ini.

## Teknologi

- Flutter / Dart
- Material 3
- SharedPreferences untuk penyimpanan preferensi lokal
- Table Calendar untuk kalender
- Flutter Local Notifications untuk pengingat tugas

## Menjalankan aplikasi

Pastikan Flutter SDK sudah terpasang, lalu jalankan:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Untuk membuat APK debug:

```bash
flutter build apk --debug
```

APK akan tersedia di `build/app/outputs/flutter-apk/app-debug.apk`.

Untuk APK release:

```bash
flutter build apk --release
```

Konfigurasi signing release perlu disiapkan sendiri sebelum distribusi publik.

## Catatan pengembangan

Data catatan yang sudah tersimpan menggunakan key SharedPreferences `notes` dengan properti `judul` dan `deskripsi`. Format tersebut tetap dipertahankan agar catatan lama tidak hilang saat pembaruan.

Sebagian fitur jadwal/checklist masih memakai penyimpanan lokal sederhana. Sinkronisasi cloud, backup/restore, dan pengelolaan akun belum diaktifkan.

## CI

GitHub Actions menjalankan analisis statis dan pengujian widget pada setiap push dan pull request.
