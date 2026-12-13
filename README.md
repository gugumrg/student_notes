# Student Notes

Aplikasi belajar berbasis Flutter untuk mengelola catatan, tugas, checklist, jadwal kelas, dan agenda kalender secara lokal di perangkat.

## Fitur

- **Beranda Material 3** dengan navigasi dan pintasan fitur.
- **Catatan**: tambah, edit, hapus, cari judul/isi, dan urungkan penghapusan.
- **Tugas**: simpan judul, deskripsi, tenggat, serta pengingat notifikasi lokal.
- **Checklist**: tambah, tandai selesai, lihat progres, hapus, dan urungkan penghapusan. Status selesai tetap tersimpan.
- **Jadwal kelas**: tambah, edit, hapus, dan simpan jadwal berdasarkan hari; data tetap ada setelah aplikasi ditutup.
- **Pencarian terpadu**: cari catatan, checklist, tugas, dan jadwal dari satu halaman. Tombol muat ulang menyegarkan data yang baru diubah.
- **Kalender**: kalender bulanan dan pemilihan tanggal.

## Teknologi

- Flutter 3.50.3 / Dart 3
- Material 3
- SharedPreferences untuk penyimpanan lokal
- Table Calendar
- Flutter Local Notifications dan timezone perangkat
- Android Gradle Plugin 9.1.1, Gradle 9.3.1, Java 17

## Menjalankan aplikasi

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Build APK

APK debug:

```bash
flutter build apk --debug
```

APK release untuk uji instalasi langsung:

```bash
flutter build apk --release
```

Hasil build berada di `build/app/outputs/flutter-apk/`.

Build release CI menggunakan debug signing agar dapat dipasang untuk pengujian. Untuk distribusi resmi/Play Store, siapkan keystore release pribadi dan konfigurasi signing sebelum publikasi.

## Pengingat tugas di Android

Aplikasi meminta izin notifikasi saat pengguna membuat pengingat. Pada beberapa versi Android, pengiriman alarm tepat waktu juga bergantung pada izin alarm terjadwal dan pengaturan baterai perangkat. Pastikan notifikasi diizinkan pada pengaturan aplikasi.

## Penyimpanan dan kompatibilitas

- Catatan lama tetap memakai SharedPreferences key `notes` dengan properti `judul` dan `deskripsi`.
- Checklist mempertahankan key `checklistItems`; status selesai disimpan terpisah pada `checklistChecked`.
- Jadwal kelas disimpan pada key `schedules` dalam format JSON. Entri jadwal teks lama tetap dapat dibaca.
- Data disimpan di perangkat. Sinkronisasi akun/cloud dan backup lintas perangkat belum tersedia.

## CI

GitHub Actions memasang dependency, menjalankan analyzer dan widget tests, membangun APK debug serta release, lalu mengunggah keduanya sebagai artifact. Artifact tersedia pada halaman Actions setelah seluruh job berhasil.
