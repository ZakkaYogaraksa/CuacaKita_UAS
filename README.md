
# CuacaKita

CuacaKita adalah aplikasi informasi cuaca berbasis Flutter yang menampilkan kondisi cuaca berdasarkan kota yang dicari pengguna.

## Fitur Utama

- Pencarian kota secara manual
- Informasi suhu dan kondisi cuaca saat ini
- Informasi suhu terasa, kelembapan, dan kecepatan angin
- Prakiraan cuaca selama lima hari
- Dark mode dan light mode
- Indikator loading, pesan error, dan tombol coba lagi

## Teknologi

- Flutter dan Dart
- Paket `http`
- Open-Meteo Geocoding API
- Open-Meteo Forecast API
- FutureBuilder untuk menangani proses asynchronous

## Cara Menjalankan

1. Instal Flutter SDK dan siapkan emulator Android atau perangkat.
2. Clone repository ini.
3. Buka folder project di VS Code.
4. Jalankan `flutter pub get`.
5. Jalankan `flutter run`.

Aplikasi memerlukan koneksi internet untuk mengambil data cuaca.

## Sumber Data

- https://open-meteo.com/en/docs/geocoding-api
- https://open-meteo.com/en/docs
