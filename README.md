# ELVANO STATION — Dual-Device PlayStation Billing System

ELVANO STATION adalah fondasi aplikasi billing rental PlayStation berbasis Flutter untuk pencatatan sesi, pembayaran, dan sinkronisasi data. Repositori ini disiapkan menuju operasional dua perangkat; status kode dan fitur yang tersedia dijelaskan apa adanya di bawah.

[![CI Verify](https://github.com/Cimuls/-elvano-billing-flutter/actions/workflows/ci_verify.yml/badge.svg)](https://github.com/Cimuls/-elvano-billing-flutter/actions/workflows/ci_verify.yml)
[![Build Release APKs](https://github.com/Cimuls/-elvano-billing-flutter/actions/workflows/build_release_apks.yml/badge.svg)](https://github.com/Cimuls/-elvano-billing-flutter/actions/workflows/build_release_apks.yml)
![Flutter](https://img.shields.io/badge/Flutter-Dart%203.5%2B-02569B?logo=flutter)
![Firebase](https://img.shields.io/badge/Firebase-optional%20integration-FFCA28?logo=firebase)
![License](https://img.shields.io/badge/license-Proprietary-lightgrey)

> **Status repository:** branch STEP 7 berisi fondasi Flutter serta modul pembayaran/laporan. UI operasional lengkap, pairing, TV display, aset brand, dan Firebase production schema belum tersedia di tree yang diperiksa. Tabel target bukan klaim seluruh fitur sudah lulus uji.

## 1. Fitur utama dan status implementasi

| Area | HP Kasir — `admin` | Android TV — `tv` |
|---|---|---|
| Target | Panel kasir, sesi, pembayaran, laporan | Display sesi dan status perangkat |
| Pairing QR/kode 6 karakter | Belum terverifikasi | Belum terverifikasi |
| Countdown Zero-Tick-Sync | Belum terverifikasi | Belum terverifikasi |
| Peringatan audio/visual 5m, 1m, habis | Belum tersedia | Belum tersedia |
| Mode standby promo | Belum tersedia | Belum tersedia |
| Offline-first outbox FIFO | Fondasi Hive/outbox tersedia; perlu uji perangkat | Client TV belum terintegrasi |
| Pembayaran CASH/TRANSFER/QRIS | Repository, form demo, ledger, dan laporan tersedia | Display status belum terintegrasi |
| Ledger append-only, VOID/REFUND OWNER | Model/repository/rules STEP 7 tersedia; perlu uji Firebase | Bukan panel transaksi |
| Laporan harian + salin rekap WA | Kalkulator dan screen laporan tersedia | Tidak berlaku |

**Konfigurasi Android aktual:** Gradle mendefinisikan flavor `admin` dan `tv`. Application ID admin `id.elvanostation`; TV `id.elvanostation.tv`. Entry point yang tersedia hanya `lib/main.dart`; `lib/main_admin.dart` dan `lib/main_tv.dart` belum ada. Workflow memakai entrypoint yang benar-benar ada. Package ID ini belum sama dengan target package ID spesifikasi produk.

## 2. Konfigurasi bisnis dan identitas visual

| Unit target | Tarif |
|---|---:|
| PS3 unit 1–2 | Rp5.000/jam |
| PS4 unit 1–2 | Rp7.000/jam |
| Steam Deck unit 1–2 | Rp7.000/jam |

| Token @elvano_station | Hex |
|---|---|
| bgPrimary | `#080B12` |
| bgSurface | `#151B27` |
| bgBorder | `#252D3A` |
| Electric Blue | `#0866FF` |
| Lime Green | `#B7FF00` |
| Fox Orange | `#FF7518` |

Nilai di atas adalah spesifikasi bisnis dan brand, bukan bukti seluruh seed/perangkat atau token sudah tertanam di aplikasi.

## 3. Arsitektur sistem

```text
HP Admin / Kasir
      |
      v
Flutter UI + Repository
      |
      +----> Hive local boxes / Outbox FIFO
      |                 |
      |                 v
      +------------> Sync Engine
                        |
                        v
              Firebase Auth / Firestore
                        |
                        v
               Realtime Database
                        |
                        v
                 TV Client (target)
```

| Stack | Peran |
|---|---|
| Flutter + Riverpod | UI dan state |
| go_router | Navigasi |
| Hive | Penyimpanan offline/outbox |
| Firebase Auth / Firestore / RTDB | Backend target |
| Gradle 8.9, AGP 8.7.3, Kotlin 2.1.0 | Build Android |
| JDK 17 | Toolchain |

Dokumen STEP 1–6 belum ada di repository. Dokumen aktual: [STEP 7 — Pembayaran & Riwayat](docs/07_payments_and_reports.md).

## 4. Prasyarat dan aset manual

- Flutter stable dengan Dart SDK `>=3.5.0 <4.0.0` (lihat `pubspec.yaml`).
- Java JDK 17 (Gradle 8.9 dan AGP 8.7.3).
- Android SDK/platform tools.
- Firebase CLI dan FlutterFire CLI saat menyiapkan backend.

Aset manual yang ditargetkan:
- `assets/branding/`: `wordmark_elvano.png`, `mascot_standby.png`, `mascot_active.png`, `mascot_warning.png`, `mascot_timeup.png`.
- `assets/audio/`: `warn_5m.mp3`, `warn_1m.mp3`, `time_up.mp3` (huruf kecil, trim jeda awal).
- `assets/fonts/`: `BarlowCondensed-Bold.ttf`, `BarlowCondensed-ExtraBold.ttf`, `Inter-Regular.ttf`, `Inter-SemiBold.ttf`, `Inter-Bold.ttf`.

Folder aset saat ini hanya slot `.gitkeep`; file media belum ada. Setelah font ditambahkan, daftarkan family/file pada blok `flutter: fonts:` di `pubspec.yaml`, lalu `flutter pub get`. Jangan aktifkan deklarasi aset yang belum tersedia.

## 5. Setup environment dan Firebase

```bash
git clone https://github.com/Cimuls/-elvano-billing-flutter.git
cd -elvano-billing-flutter
cp .env.example .env
flutter pub get
```

`.env.example` berformat JSON untuk `--dart-define-from-file=.env`. Isinya hanya konfigurasi non-rahasia. Dart-defines tertanam di APK; jangan menaruh password, private key, PIN, atau kredensial Admin di sana.

Source aktif membaca `USE_FIREBASE` dan Firebase dart-defines `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_DATABASE_URL`. `RENTAL_ID` masih konstanta; `APP_ENV`, `FIREBASE_REGION`, dan `ENABLE_DEV_DEMO_CONTROLS` belum dikonsumsi source.

Firebase project/FlutterFire config perlu disiapkan untuk tiap flavor setelah entrypoint terpisah tersedia. File aktual yang ada: `firestore.rules` dan `firestore.indexes.json`. `firebase.json` mengatur Firestore saja. `database.rules.json` belum ada; jangan deploy RTDB sebelum rules dibuat dan ditinjau sesuai skema database nyata. Lihat [Environment & Secrets](docs/08_environment_and_secrets.md) dan [Checklist Rilis](docs/08_release_checklist.md).

## 6. Run dan build Android

### Mode offline

```bash
flutter run --flavor admin -t lib/main.dart --dart-define-from-file=.env
flutter run --flavor tv -t lib/main.dart --dart-define-from-file=.env
```

Pastikan `USE_FIREBASE` bernilai string `"false"`. Kedua flavor memakai entrypoint yang tersedia; UI/landscape/Leanback TV terpisah belum diverifikasi.

### Mode Firebase

Sediakan nilai Firebase dart-defines melalui lingkungan aman, lalu:

```bash
flutter run --flavor admin -t lib/main.dart --dart-define=USE_FIREBASE=true --dart-define=FIREBASE_API_KEY=<client-key> --dart-define=FIREBASE_APP_ID=<app-id> --dart-define=FIREBASE_MESSAGING_SENDER_ID=<sender-id> --dart-define=FIREBASE_PROJECT_ID=<project-id> --dart-define=FIREBASE_DATABASE_URL=<database-url>
```

Hindari command history/log publik. Firebase client config bukan Firebase Admin service account.

### Build APK lokal

```bash
flutter build apk --release --flavor admin -t lib/main.dart --dart-define=USE_FIREBASE=false
flutter build apk --release --flavor tv -t lib/main.dart --dart-define=USE_FIREBASE=false
```

Output standar di `build/app/outputs/flutter-apk/`. Tanpa `android/key.properties`, Gradle memberi warning dan memakai debug signing. APK itu untuk pengujian, bukan distribusi produksi. Gradle dapat dipaksa mewajibkan signing dengan property `-PrequireReleaseSigning=true` atau environment `ORG_GRADLE_PROJECT_requireReleaseSigning=true`.

### Instalasi Android TV / TV Box AOSP

- Sideload via flashdisk atau aplikasi transfer seperti Send Files to TV.
- Atau aktifkan Developer Options/Network Debugging, lalu `adb connect <ip-tv>:5555` dan `adb install -r <nama-apk>`.
- Izinkan instalasi dari sumber yang dipakai.
- Pada HP Android 13+, periksa izin notifikasi aplikasi jika notifikasi sistem digunakan.

### Build APK tanpa PC

Buka repositori di GitHub Mobile/browser HP → **Actions** → **Build Release APKs** → **Run workflow**. Pilih target, mode, dan Firebase. Setelah selesai, buka bagian **Artifacts** dan unduh APK. Build offline pertama bisa tanpa signing secrets; artifact diberi suffix `debug-signed`.

## 7. Struktur folder aktual (ringkas)

```text
.
├── .github/{PULL_REQUEST_TEMPLATE.md,workflows/}
├── android/app/{build.gradle.kts,src/admin,src/tv}/
├── assets/{branding,audio,fonts}/.gitkeep
├── docs/{07_payments_and_reports.md,08_environment_and_secrets.md,08_release_checklist.md}
├── lib/{core,features}/
├── test/
├── .env.example
├── firebase.json
├── firestore.indexes.json
├── firestore.rules
├── pubspec.yaml
└── CONTRIBUTING.md
```

Tidak ada `pubspec.lock`, Gradle wrapper script/JAR, `main_admin.dart`, `main_tv.dart`, `database.rules.json`, atau Firebase options per flavor pada tree awal yang diperiksa.

## 8. Pengujian dan verifikasi

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --reporter expanded
python3 -m json.tool firebase.json
python3 -m json.tool firestore.indexes.json
firebase emulators:exec --only firestore "echo 'Firestore emulator ready'"
```

Uji rules dengan Firestore Emulator Suite: akses OWNER/CASHIER, create transaction, VOID, dan larangan delete. Firestore rules tidak menguji RTDB rules.

## 9. Keamanan dan batasan sistem

- Jangan commit `android/key.properties`, keystore, `.env`, Service Account JSON, token, password, atau PIN plaintext.
- Ledger dirancang append-only: VOID adalah perubahan status audit terbatas; refund adalah transaksi negatif baru. Uji rules di Emulator sebelum deploy.
- PIN harus berupa salted hash, bukan plaintext.
- Zero-Tick-Sync memerlukan client TV dan pengujian perangkat; belum diklaim aktif.
- Saat internet mati total, Firebase cloud tidak dapat menerima perintah baru HP ke TV. Roadmap v1.1: adapter WebSocket LAN port 8080 setelah protokol dan keamanan ditetapkan.

## 10. Kontribusi, dokumentasi, dan lisensi

Ikuti [CONTRIBUTING.md](CONTRIBUTING.md). Dokumentasi yang tersedia:
- [STEP 7 — Pembayaran & Riwayat](docs/07_payments_and_reports.md)
- [STEP 8 — Environment & Secrets](docs/08_environment_and_secrets.md)
- [STEP 8 — Checklist Rilis](docs/08_release_checklist.md)

Dokumentasi STEP 1–6 belum ada di repository yang diperiksa; tautan tidak dibuat.

**Lisensi:** Proprietary / Internal Business Use — Elvano Station. Untuk membuka proyek dengan MIT, tambahkan file `LICENSE` berisi teks resmi MIT setelah pemilik hak cipta menyetujui perubahan lisensi.
