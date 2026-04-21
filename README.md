# TokoSembako - Aplikasi E-Commerce Sembako Flutter + Firebase

Aplikasi belanja kebutuhan pokok (sembako) berbasis Flutter dengan backend Firebase.

---

## 🗂️ Struktur Proyek

```
lib/
├── main.dart
├── firebase_options.dart          ← Di-generate oleh FlutterFire CLI
├── models/
│   ├── user_model.dart
│   ├── product_model.dart
│   └── cart_item_model.dart
├── providers/
│   ├── auth_provider.dart         ← Firebase Auth
│   ├── product_provider.dart      ← Firestore products
│   └── cart_provider.dart         ← Firestore cart
├── screens/
│   ├── splash_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home/
│   │   └── home_screen.dart
│   ├── product/
│   │   └── product_detail_screen.dart
│   ├── cart/
│   │   └── cart_screen.dart
│   └── checkout/
│       └── checkout_screen.dart
└── widgets/
    ├── product_card.dart
    ├── category_chip.dart
    └── shimmer_card.dart
```

---

## 🚀 Cara Setup

### 1. Install Dependencies Flutter
```bash
flutter pub get
```

### 2. Buat Project Firebase
1. Buka [console.firebase.google.com](https://console.firebase.google.com)
2. Klik **"Add project"** → beri nama (contoh: `toko-sembako`)
3. Aktifkan **Google Analytics** (opsional)

### 3. Setup Firebase Authentication
1. Di Firebase Console → **Authentication** → **Get started**
2. Aktifkan provider **Email/Password**

### 4. Setup Cloud Firestore
1. Di Firebase Console → **Firestore Database** → **Create database**
2. Pilih mode **Production** atau **Test**
3. Pilih region terdekat (contoh: `asia-southeast2` untuk Jakarta)

#### Firestore Security Rules (untuk development):
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /products/{productId} {
      allow read: if request.auth != null;
      allow write: if false; // Hanya admin
    }
    match /users/{userId}/cart/{cartId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /orders/{orderId} {
      allow create: if request.auth != null;
      allow read: if request.auth != null && resource.data.userId == request.auth.uid;
    }
  }
}
```

### 5. Hubungkan Flutter dengan Firebase (FlutterFire CLI)

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Login ke Firebase
firebase login

# Konfigurasi otomatis (jalankan di root proyek)
flutterfire configure
```

Perintah ini akan **otomatis mengisi** file `lib/firebase_options.dart`.

### 6. Tambahkan google-services.json (Android)
File akan otomatis ditambahkan oleh FlutterFire CLI ke `android/app/`.

### 7. Jalankan Aplikasi
```bash
flutter run
```

---

## 🛠️ Fitur Aplikasi

| Fitur | Keterangan |
|-------|-----------|
| 🔐 Register | Daftar akun baru dengan nama, email, telepon, password |
| 🔑 Login | Masuk dengan email & password via Firebase Auth |
| 🏠 Home | Daftar produk sembako dengan filter kategori & pencarian |
| 🔍 Search | Cari produk berdasarkan nama atau kategori |
| 📦 Detail Produk | Info lengkap produk, harga, stok, rating |
| 🛒 Keranjang | Tambah/kurangi produk, hapus item, total harga |
| ✅ Checkout | Isi alamat, pilih metode pembayaran, buat pesanan |
| ✨ Shimmer Loading | Animasi loading saat mengambil data |

---

## 📦 Kategori Produk Sembako

- Beras & Tepung
- Minyak & Gula
- Bumbu & Rempah
- Mie & Pasta
- Minuman
- Snack
- Produk Susu

> Data produk akan otomatis di-seed ke Firestore saat pertama kali aplikasi dijalankan.

---

## 🎨 Tema Warna

| Elemen | Warna |
|--------|-------|
| Primary | `#2D6A4F` (Hijau Tua) |
| Secondary | `#F4A261` (Oranye) |
| Background | `#F9F9F4` (Krem) |

---

## 📋 Dependencies

```yaml
firebase_core: ^2.27.0
firebase_auth: ^4.17.9
cloud_firestore: ^4.15.9
provider: ^6.1.2
cached_network_image: ^3.3.1
google_fonts: ^6.2.1
shimmer: ^3.0.0
badges: ^3.1.2
fluttertoast: ^8.2.4
intl: ^0.19.0
```
