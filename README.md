# 🍽️ ResepKu – Aplikasi Resep Masakan Berbasis Flutter

ResepKu adalah aplikasi mobile berbasis Flutter yang menyediakan informasi berbagai resep masakan. Aplikasi ini memungkinkan pengguna mencari resep, melihat detail bahan dan instruksi memasak, menyimpan resep favorit, mengatur jadwal memasak, serta mengelola resep pribadi.

Project ini dikembangkan sebagai tugas Ujian Akhir Semester (UAS) mata kuliah Pemrograman Mobile, sebagai pengembangan dari aplikasi yang telah dibuat pada Ujian Tengah Semester (UTS).

## 📱 Fitur Aplikasi

### 1. Home
- Menampilkan daftar resep makanan.
- Mengambil data resep dari TheMealDB API.
- Menyediakan pencarian resep berdasarkan nama makanan.
- Menyediakan filter berdasarkan kategori makanan.

### 2. Detail Resep
- Menampilkan gambar dan nama makanan.
- Menampilkan kategori dan asal makanan.
- Menampilkan daftar bahan dan takarannya.
- Menampilkan instruksi atau langkah-langkah memasak.

### 3. Favorite
- Menambahkan resep ke daftar favorit.
- Menampilkan resep yang telah disimpan.
- Menghapus resep dari daftar favorit.
- Menggunakan SQLite sebagai penyimpanan lokal.

### 4. Meal Planner
- Membuat jadwal memasak berdasarkan resep.
- Menampilkan daftar jadwal yang telah dibuat.
- Mengubah dan menghapus jadwal memasak.
- Menyimpan data jadwal menggunakan SQLite.

### 5. Notifikasi Pengingat
- Memberikan pengingat jadwal memasak.
- Menggunakan notifikasi lokal pada perangkat.
- Terintegrasi dengan fitur Meal Planner.

### 6. Resep Saya
- Menambahkan resep pribadi.
- Mengisi nama, kategori, asal makanan, bahan, dan instruksi memasak.
- Memilih gambar resep dari galeri perangkat.
- Melihat detail resep pribadi.
- Mengedit dan menghapus resep.
- Menyimpan data resep menggunakan SQLite.

### 7. Profile
- Menyediakan halaman profil dalam navigasi utama aplikasi.

## 🛠️ Teknologi yang Digunakan

| Teknologi / Package | Fungsi |
|---|---|
| Flutter | Framework pengembangan aplikasi mobile |
| Dart | Bahasa pemrograman |
| TheMealDB API | Sumber data resep makanan |
| HTTP | Mengirim permintaan dan menerima data API |
| SQLite | Penyimpanan data lokal |
| sqflite | Integrasi SQLite dengan Flutter |
| path | Mengelola lokasi dan direktori file |
| image_picker | Memilih gambar dari galeri perangkat |
| path_provider | Mengakses direktori penyimpanan aplikasi |
| flutter_local_notifications | Menampilkan notifikasi lokal |
| timezone | Mengelola zona waktu notifikasi |
| flutter_timezone | Mendapatkan zona waktu perangkat |
| shared_preferences | Menyimpan data sederhana secara lokal |
| cupertino_icons | Menyediakan ikon bergaya Cupertino |

## 📂 Struktur Project

```text
resepku_uas/
│
├── android/
├── ios/
├── lib/
│   ├── models/
│   │   └── meal.dart
│   │
│   ├── screens/
│   │   ├── home_page.dart
│   │   ├── meal_detail_page.dart
│   │   ├── favorite_page.dart
│   │   ├── meal_planner_page.dart
│   │   ├── my_recipes_page.dart
│   │   └── profile_page.dart
│   │
│   ├── services/
│   │   ├── meal_service.dart
│   │   ├── database_service.dart
│   │   └── notification_service.dart
│   │
│   └── main.dart
│
├── assets/
├── test/
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## ⚙️ Persyaratan Sistem

Sebelum menjalankan aplikasi, pastikan perangkat pengembangan telah memiliki:

- Flutter SDK.
- Dart SDK.
- Android Studio atau Visual Studio Code.
- Android Emulator atau perangkat Android.
- Koneksi internet untuk mengambil data dari TheMealDB API.

## 🚀 Cara Instalasi dan Menjalankan Project

1. Clone repository:

```bash
git clone [URL_REPOSITORY]
```

2. Masuk ke direktori project:

```bash
cd resepku_uas
```

3. Install seluruh dependency:

```bash
flutter pub get
```

4. Periksa konfigurasi project:

```bash
flutter doctor
```

5. Jalankan aplikasi:

```bash
flutter run
```

## 🌐 Sumber Data API

Aplikasi ResepKu menggunakan TheMealDB API sebagai sumber data resep makanan.

Website: https://www.themealdb.com/

Dokumentasi API: https://www.themealdb.com/api.php

API digunakan untuk memperoleh informasi resep, kategori makanan, gambar, bahan-bahan, dan instruksi memasak.

## 💾 Penyimpanan Data

Aplikasi menggunakan SQLite untuk menyimpan data secara lokal pada perangkat.

Data yang disimpan meliputi:
- Resep favorit.
- Jadwal memasak.
- Resep pribadi pengguna.

Gambar resep pribadi disalin ke direktori penyimpanan internal aplikasi agar tetap tersedia setelah aplikasi ditutup.

## 🧪 Pemeriksaan Project

Untuk memeriksa kesalahan dan kualitas kode, jalankan:

```bash
flutter analyze
```

Untuk menjalankan pengujian otomatis:

```bash
flutter test
```

## 👨‍💻 Pengembangan

Project ini dikembangkan sebagai tugas Ujian Akhir Semester (UAS) mata kuliah Pemrograman Mobile.

**Nama Aplikasi:** ResepKu  
**Framework:** Flutter  
**Bahasa Pemrograman:** Dart  
**Platform:** Android  
**Jenis Project:** Aplikasi Resep Masakan

---

**ResepKu – Temukan, Simpan, dan Kelola Resep Masakan Favoritmu!** 🍽️