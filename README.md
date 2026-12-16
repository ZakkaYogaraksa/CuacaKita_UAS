# CuacaKita - Aplikasi Informasi & Prakiraan Cuaca

**CuacaKita** adalah aplikasi mobile berbasis Flutter dan bahasa pemrograman Dart yang menyajikan informasi cuaca saat ini, prakiraan cuaca harian, detail parameter cuaca per jam, serta perbandingan cuaca antarkota secara dinamis menggunakan layanan Open-Meteo API.

Aplikasi ini merupakan hasil pengembangan berkelanjutan dari tugas Ujian Tengah Semester (UTS) untuk memenuhi tugas Ujian Akhir Semester (UAS) Matakuliah Pemrograman Mobile.

## Fitur Utama (Versi UTS)
- **Pencarian Kota:** Mencari lokasi kota di seluruh dunia menggunakan layanan Open-Meteo Geocoding API.
- **Informasi Cuaca Saat Ini:** Menampilkan suhu aktual, deskripsi kondisi cuaca, suhu terasa (*feels like*), kelembapan udara, dan kecepatan angin.
- **Prakiraan Cuaca 5 Hari:** Menampilkan ringkasan suhu maksimum dan minimum harian selama lima hari ke depan.
- **Tema Terang & Gelap (*Light & Dark Mode*):** Mendukung pergantian tema antarmuka untuk kenyamanan membaca.
- **Penanganan State Asinkron:** Menampilkan indikator *loading*, tampilan data saat sukses, serta pesan kesalahan (*error handling*) lengkap dengan tombol coba lagi.

## Fitur & Halaman Baru (Pengembangan UAS)
1. **Halaman Detail Prakiraan Harian & Per Jam (`DetailWeatherScreen`):**
   - Diakses dengan mengetuk salah satu kartu pada daftar **Prakiraan 5 Hari** di halaman utama.
   - Menyajikan parameter cuaca harian lanjutan meliputi **Indeks UV Maksimal** (beserta kategorinya), **Total Curah Hujan (mm)**, **Kecepatan Angin Maksimal**, serta waktu **Matahari Terbit & Terbenam**.
   - Menampilkan daftar **Prakiraan Per Jam (00:00 – 23:00)** secara horizontal yang memuat suhu dan persentase peluang hujan di setiap jam.
2. **Halaman Cuaca Kota Populer (`CompareCitiesScreen`):**
   - Diakses melalui tombol ikon kota pada bagian *header* halaman utama.
   - Mengambil dan membandingkan data cuaca *real-time* dari beberapa kota besar di Indonesia (Malang, Surabaya, Jakarta, Bandung, Denpasar) secara paralel menggunakan `Future.wait`.
   - Pengguna dapat mengetuk salah satu kartu kota untuk langsung memuat detail lengkap cuaca kota tersebut di halaman utama.

## Teknologi & Package yang Digunakan
- **Framework:** Flutter SDK
- **Bahasa Pemrograman:** Dart
- **Package Eksternal:** `http` (untuk melakukan permintaan HTTP ke REST API Open-Meteo)
- **Sumber Data API:**
  - Open-Meteo Geocoding API (`https://geocoding-api.open-meteo.com/v1/search`)
  - Open-Meteo Weather Forecast API (`https://api.open-meteo.com/v1/forecast`)

## Struktur Folder Utama
```text
lib/
├── main.dart
├── models/
│   ├── location_model.dart
│   ├── weather_model.dart
│   └── detail_weather_model.dart
├── services/
│   └── weather_service.dart
├── utils/
│   └── weather_helper.dart
└── screens/
    ├── home_screen.dart
    ├── detail_weather_screen.dart
    └── compare_cities_screen.dart