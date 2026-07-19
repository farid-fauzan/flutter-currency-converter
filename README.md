# Currency Converter - Setup Instructions

Project ini sudah berisi semua kode Dart (`lib/`) dan `pubspec.yaml`.
Folder platform (android, ios, dll) belum ada karena harus di-generate
pakai Flutter SDK yang terpasang di komputermu.

## Langkah Setup di Komputer Rumah

1. Pastikan Flutter SDK sudah terpasang. Cek dengan:
   ```
   flutter --version
   ```
   Kalau belum ada, install dulu dari https://docs.flutter.dev/get-started/install

2. Extract file zip ini ke folder, misal `currency_converter/`

3. Buka terminal, masuk ke folder tersebut:
   ```
   cd currency_converter
   ```

4. Generate folder platform (android, ios, dll) dengan command ini.
   PENTING: jalankan `flutter create .` (pakai titik), BUKAN `flutter create currency_converter`,
   supaya tidak menimpa folder lib/ dan pubspec.yaml yang sudah ada:
   ```
   flutter create .
   ```

5. Install semua dependency:
   ```
   flutter pub get
   ```

6. Buka project ini di IntelliJ / Android Studio:
   - File → Open → pilih folder `currency_converter`
   - Pastikan plugin Flutter & Dart sudah terpasang di IntelliJ

7. Jalankan aplikasi:
   ```
   flutter run
   ```
   atau tekan tombol Run di IntelliJ setelah pilih device/emulator.

## Struktur Project

```
lib/
├── main.dart                       # Entry point aplikasi
├── models/
│   └── currency_pair.dart          # Model data pasangan mata uang
├── services/
│   ├── api_service.dart            # Koneksi ke API frankfurter.app
│   └── database_helper.dart        # Database lokal (sqflite) untuk favorit
├── providers/
│   └── currency_provider.dart      # State management (Provider)
└── screens/
    └── home_screen.dart            # UI utama + drawer favorit
```

## Fitur yang Sudah Ada
- Konversi mata uang real-time lewat API frankfurter.app
- Simpan & lihat pasangan mata uang favorit lewat drawer menu (database lokal SQLite)
- Validasi input nominal
- State management pakai Provider

## Yang Masih Perlu Dikerjakan
- Ganti ic_launcher (custom icon) di `android/app/src/main/res/`
- Build APK release: `flutter build apk --release`
- Setup akun Google Play Console & rilis/draf
- Screenshot UI untuk laporan
