# STEP 8 — Environment, Signing, dan GitHub Secrets

## Konfigurasi non-rahasia

`.env.example` adalah JSON untuk `--dart-define-from-file=.env`. Nilai `--dart-define` tertanam dalam binary APK; jangan masukkan password, PIN, private key, atau kredensial Admin ke file tersebut.

Source saat ini membaca `USE_FIREBASE` serta Firebase dart-defines `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID`, dan `FIREBASE_DATABASE_URL`. `RENTAL_ID` masih konstanta di AppConfig. `APP_ENV`, `FIREBASE_REGION`, dan `ENABLE_DEV_DEMO_CONTROLS` belum dibaca source aktif.

## GitHub Repository Secrets

Tambahkan secrets berikut pada `Cimuls/-elvano-billing-flutter`:

| Secret | Isi Base64 | Kegunaan |
|---|---|---|
| `ANDROID_KEYSTORE_BASE64` | `android/app/upload-keystore.jks` | Signing APK produksi |
| `ANDROID_KEY_PROPERTIES_BASE64` | `android/key.properties` | Alias/password/lokasi keystore |
| `GOOGLE_SERVICES_ADMIN_BASE64` | Google Services JSON admin | Konfigurasi Android Firebase admin |
| `GOOGLE_SERVICES_TV_BASE64` | Google Services JSON TV | Konfigurasi Android Firebase TV |
| `FIREBASE_OPTIONS_ADMIN_DART_BASE64` | Dart options FlutterFire admin | Client options admin |
| `FIREBASE_OPTIONS_TV_DART_BASE64` | Dart options FlutterFire TV | Client options TV |

Workflow memerlukan dua secret Firebase untuk flavor yang dipilih saat `use_firebase=true`. File hasil decode hanya berada di runner, tidak di-commit. File Dart options harus berupa hasil FlutterFire yang berisi field `apiKey`, `appId`, `messagingSenderId`, `projectId`; workflow mengekstrak nilai itu untuk dart-defines.

## Membuat upload keystore

```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias elvano-upload
cp android/key.properties.example android/key.properties
```

Isi `android/key.properties` dengan kredensial lokal dan pastikan `storeFile=upload-keystore.jks`. Jangan commit `key.properties` atau file JKS.

## Encode Base64

Linux / Termux Android:

```bash
base64 -w 0 android/app/upload-keystore.jks
base64 -w 0 android/key.properties
base64 -w 0 google-services-admin.json
base64 -w 0 google-services-tv.json
base64 -w 0 firebase_options_admin.dart
base64 -w 0 firebase_options_tv.dart
```

macOS:

```bash
base64 android/app/upload-keystore.jks | tr -d '\n'
base64 android/key.properties | tr -d '\n'
```

PowerShell Windows:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("android/app/upload-keystore.jks"))
[Convert]::ToBase64String([IO.File]::ReadAllBytes("android/key.properties"))
```

Salin hasil Base64 ke secret yang sesuai. Jangan masukkan hasil encode ke issue, chat publik, atau commit.

## Menambahkan Secrets lewat HP

1. Buka repository di browser HP dan login sebagai pemilik/admin.
2. Buka **Settings** repository. Jika menu tidak tampak, aktifkan **Desktop site**.
3. Pilih **Secrets and variables** → **Actions**.
4. Tekan **New repository secret**.
5. Isi nama secret persis seperti tabel, tempel Base64, lalu simpan.
6. Ulangi untuk secret yang diperlukan. GitHub tidak menampilkan ulang nilainya.
7. GitHub Mobile dapat digunakan untuk membuka Actions; pengelolaan secret umumnya lebih mudah di browser.

## Mode build dan keamanan

- `USE_FIREBASE=false`: build offline tidak membutuhkan Firebase secrets.
- `USE_FIREBASE=true`: perlu Google Services JSON dan Dart options sesuai flavor.
- Tanpa signing secrets lengkap, workflow memperingatkan dan menamai APK dengan suffix `debug-signed`; jangan distribusikan sebagai rilis produksi.
- Push tag `v*` memaksa Firebase + APP_ENV prod + release signing; lengkapi semua secrets sebelum membuat tag.
- Jangan pernah memasukkan Firebase Admin Service Account ke APK. Admin SDK hanya boleh berjalan di server tepercaya.
