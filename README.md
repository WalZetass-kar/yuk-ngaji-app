# YUK NGAJI - Quran Reading Tracker

Aplikasi pemantau kegiatan mengaji mingguan mahasiswa **Politeknik LP3I Pekanbaru**.

## Fitur Utama

- **Dashboard User**: Salam, periode aktif, countdown, tugas juz, progress, pengumuman
- **Dashboard Admin**: Statistik anggota, verifikasi laporan, pengingat
- **Dashboard Super Admin**: Grafik partisipasi, total khatam, pengelolaan penuh
- **Pembagian Juz**: Otomatis, acak, atau manual
- **Notifikasi FCM**: Push notification otomatis & manual
- **Laporan**: Export PDF & Excel dengan grafik

## Tech Stack

- **Frontend**: Flutter 3.16+ (Material Design 3)
- **State Management**: Riverpod
- **Routing**: GoRouter
- **Backend**: Supabase (Auth, PostgreSQL, RLS, Realtime, Storage)
- **Push Notification**: Firebase Cloud Messaging (FCM)
- **Architecture**: Clean Architecture + MVVM

## Persiapan

### 1. Supabase

1. Buat project di [supabase.com](https://supabase.com)
2. Jalankan SQL migration di `supabase/migrations/001_initial_schema.sql` melalui SQL Editor
3. Copy `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dari project settings

### 2. Firebase

1. Buat project di [Firebase Console](https://console.firebase.google.com)
2. Daftarkan Android & iOS app
3. Download `google-services.json` (Android) dan `GoogleService-Info.plist` (iOS)
4. Enable Cloud Messaging di Firebase Console

### 3. Environment Variables

Buat file `lib/.env.dart`:
```dart
class Env {
  static const supabaseUrl = 'https://your-project.supabase.co';
  static const supabaseAnonKey = 'your-anon-key';
}
```

Atau gunakan `--dart-define` saat build:
```bash
flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co --dart-define=SUPABASE_ANON_KEY=your-key
```

### 4. Install Dependencies

```bash
flutter pub get
```

### 5. Jalankan

```bash
flutter run
```

## Struktur Proyek

```
lib/
├── main.dart                          # Entry point
├── app.dart                           # MaterialApp configuration
├── core/
│   ├── constants/                     # Colors, strings, enums
│   ├── models/                        # Data models
│   ├── router/                        # GoRouter configuration
│   ├── services/                      # Supabase, FCM, Auth services
│   ├── theme/                         # Material 3 theme
│   ├── utils/                         # Validators, formatters, helpers
│   └── widgets/                       # Reusable UI components
├── features/
│   ├── splash/                        # Splash screen
│   ├── auth/                          # Login
│   ├── home/                          # Navigation shell
│   ├── dashboard/                     # User/Admin/SuperAdmin dashboard
│   ├── tasks/                         # Tugas mengaji
│   ├── history/                       # Riwayat
│   ├── announcements/                 # Pengumuman
│   ├── profile/                       # Profil user
│   ├── notifications/                 # Riwayat notifikasi
│   ├── admin/                         # Admin features
│   ├── super_admin/                   # Super Admin features
│   └── reports/                       # Laporan & statistik
supabase/
├── migrations/
│   └── 001_initial_schema.sql         # Database schema
└── functions/
    └── send-notification/
        └── index.ts                   # FCM Edge Function
```

## Database Tables

| Table | Description |
|-------|-------------|
| `users` | Data pengguna (extends Supabase Auth) |
| `groups` | Kelompok mengaji |
| `periods` | Periode kegiatan |
| `juz_assignments` | Pembagian juz per periode |
| `progress` | Progres pengguna |
| `announcements` | Pengumuman |
| `notifications` | Riwayat notifikasi |
| `reports` | Laporan |
| `settings` | Pengaturan sistem |

## Role

| Role | Akses |
|------|-------|
| **User** | Dashboard, tugas, riwayat, profil |
| **Admin** | + Kelola anggota, verifikasi, pengumuman |
| **Super Admin** | + Kelola periode, juz, laporan, pengaturan |

## Build APK

```bash
flutter build apk --release
```

## Build iOS

```bash
flutter build ios --release
```

## License

Proprietary - Politeknik LP3I Pekanbaru
