# Fashion On The Way

Aplikasi e-commerce fashion dengan dua role: Admin dan User.

## Fitur

### Untuk User:
- ✅ Login dan Logout
- ✅ Melihat daftar produk fashion
- ✅ Menambah produk ke keranjang
- ✅ Mengedit jumlah item di keranjang
- ✅ Menghapus item dari keranjang
- ✅ Melihat dan mengedit profil

### Untuk Admin:
- ✅ Login dan Logout
- ✅ Dashboard admin
- ✅ Melihat daftar semua user
- ✅ Mengelola produk (mengedit stok)
- ✅ Mengatur aplikasi

## Cara Menjalankan

1. Install dependencies:
```bash
flutter pub get
```

2. Jalankan aplikasi:
```bash
flutter run
```

## Akun Demo

### Admin:
- Email: `admin@example.com`
- Password: `admin123`

### User:
- Email: `user@example.com`
- Password: `user123`

## Struktur Proyek

```
lib/
├── main.dart                 # Entry point aplikasi
├── core/                     # Theme, constants, utils, database seed
├── data/                     # Repositories + data sources (local / remote)
├── domain/                   # Entities, repositories (abstraction), use cases
├── presentation/             # Screens, controllers, widgets (MVVM-ish)
├── providers/                # Legacy providers (sedang dimigrasi ke folder presentation)
├── screens/                  # Legacy screens (bertahap dipindahkan ke presentation)
└── main.dart                 # Entry point aplikasi
```

## Teknologi yang Digunakan

- Flutter 3.10.0+
- Provider (State Management)
- SharedPreferences (Local Storage)
- Material Design 3

## Catatan

Aplikasi ini menggunakan data dummy untuk demo. Dalam implementasi production, perlu terhubung ke backend API untuk:
- Autentikasi yang sebenarnya
- Manajemen produk dari database
- Manajemen user dari database
- Proses checkout yang sebenarnya
