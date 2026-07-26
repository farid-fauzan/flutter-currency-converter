# Konversi Mata Uang (Currency Converter)

Aplikasi konversi mata uang real-time berbasis Flutter. Pengguna dapat mengonversi
nominal antar mata uang menggunakan kurs terkini, menyimpan pasangan mata uang favorit,
dan melihat riwayat konversi yang pernah dilakukan.

Dibuat sebagai Tugas Proyek Akhir mata kuliah Pemrograman Android.

## Fitur

- **Konversi mata uang real-time** — mengambil daftar mata uang dan kurs terbaru dari
  REST API [`@fawazahmed0/currency-api`](https://github.com/fawazahmed0/exchange-api).
- **Pencarian mata uang** — modal pencarian untuk memilih mata uang asal/tujuan dari
  ratusan kode mata uang yang tersedia.
- **Validasi form interaktif** — nominal dan pilihan mata uang divalidasi sebelum
  konversi dijalankan, lengkap dengan pesan error di masing-masing field.
- **Pasangan favorit** — simpan pasangan mata uang yang sering dipakai, dapat diakses
  cepat lewat drawer menu.
- **Riwayat konversi** — setiap konversi yang berhasil otomatis tersimpan dan dapat
  dilihat, dihapus satu per satu, atau dihapus semua di halaman Riwayat.
- **Penyimpanan lokal** — favorit dan riwayat disimpan permanen menggunakan SQLite
  (`sqflite`) di Android/iOS/desktop, dan `shared_preferences` sebagai fallback di web.

## Arsitektur & Teknologi

| Bagian | Teknologi |
|---|---|
| UI | Flutter (Material 3) |
| State Management | [`provider`](https://pub.dev/packages/provider) (`ChangeNotifier`) + `setState` lokal |
| Data eksternal | REST API via [`http`](https://pub.dev/packages/http) |
| Data lokal | [`sqflite`](https://pub.dev/packages/sqflite) (mobile/desktop), [`shared_preferences`](https://pub.dev/packages/shared_preferences) (web) |
| Navigasi | Named routes (`Navigator`) + `Drawer` |

Struktur folder:

```
lib/
├── main.dart                        # Entry point & konfigurasi routing
├── models/
│   ├── currency_pair.dart           # Model pasangan mata uang favorit
│   └── conversion_history.dart      # Model riwayat konversi
├── services/
│   ├── api_service.dart             # Koneksi ke REST API kurs mata uang
│   └── database_helper.dart         # Penyimpanan lokal (SQLite / SharedPreferences)
├── providers/
│   └── currency_provider.dart       # State management (Provider)
└── screens/
    ├── home_screen.dart             # Halaman utama: form konversi + drawer favorit
    └── history_screen.dart          # Halaman riwayat konversi
```

## Cara Menjalankan

1. Pastikan [Flutter SDK](https://docs.flutter.dev/get-started/install) sudah terpasang:
   ```
   flutter --version
   ```
2. Clone repository dan masuk ke foldernya:
   ```
   git clone https://github.com/farid-fauzan/flutter-currency-converter.git
   cd flutter-currency-converter
   ```
3. Install dependency:
   ```
   flutter pub get
   ```
4. Jalankan aplikasi (device/emulator harus sudah tersambung):
   ```
   flutter run
   ```

## Build APK Release

```
flutter build apk --release -t lib/main.dart
```

APK hasil build ada di `build/app/outputs/flutter-apk/app-release.apk`.

> Catatan: gunakan flag `-t lib/main.dart` secara eksplisit — pada beberapa
> instalasi Flutter di Windows, target default tanpa flag ini bisa gagal
> di-resolve saat build dijalankan lewat Gradle.

## Screenshot

_Tambahkan screenshot UI aplikasi di sini._

## Lisensi

Proyek ini dibuat untuk keperluan akademik (Tugas Proyek Akhir Pemrograman Android).
