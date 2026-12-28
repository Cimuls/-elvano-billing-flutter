# STEP 8 — Checklist Rilis ELVANO STATION

## Pra-upload GitHub

- [ ] Periksa `git status`, `git diff --check`, dan seluruh staged diff.
- [ ] Audit API key, token, password, PIN plaintext, Service Account, `*adminsdk*.json`, `android/key.properties`, JKS, dan keystore.
- [ ] Pastikan `.gitignore` aktif dan file lokal rahasia tidak masuk index.
- [ ] Jalankan `flutter pub get`, format check, `flutter analyze`, dan `flutter test --reporter expanded`.
- [ ] Validasi `firebase.json` dan `firestore.indexes.json` sebagai JSON.
- [ ] Periksa sintaks kedua workflow YAML.
- [ ] Verifikasi flavor dan entrypoint aktual. Saat ini entrypoint yang ada hanya `lib/main.dart`.

## Pra-operasional Elvano Station

- [ ] Pastikan Firebase project dan RTDB memakai region `asia-southeast1` sesuai proyek sebenarnya.
- [ ] Deploy Firestore rules/indexes setelah diuji dengan Emulator Suite.
- [ ] Buat dan tinjau RTDB rules sebelum mengaktifkan client; `database.rules.json` belum ada di repository.
- [ ] Aktifkan akun OWNER dan CASHIER dengan role benar.
- [ ] Seed enam unit: 2 PS3 Rp5.000/jam, 2 PS4 Rp7.000/jam, 2 Steam Deck Rp7.000/jam.
- [ ] Tambahkan aset branding PNG dan audio MP3 teroptimasi.
- [ ] Uji pairing enam TV/client setelah implementasi pairing tersedia.
- [ ] Uji alarm 5 menit, 1 menit, dan waktu habis setelah implementasi audio tersedia.
- [ ] Uji CASH, TRANSFER, QRIS, VOID, dan REFUND OWNER.
- [ ] Uji outbox ketika jaringan putus dan pemulihan sinkronisasi ketika online.
- [ ] Uji TV setelah app ditutup, dibuka ulang, dan perangkat reboot.
- [ ] Simpan APK stabil sebelumnya. Untuk rollback, hentikan distribusi versi baru, instal APK lama, lalu verifikasi kompatibilitas data/rules.

## Perintah verifikasi lokal

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --reporter expanded
python3 -m json.tool firebase.json
python3 -m json.tool firestore.indexes.json
```

Uji Firestore rules menggunakan Firebase Emulator Suite. RTDB rules diuji terpisah setelah file rules tersedia.

## Upload branch

```bash
git add -A
git diff --cached --check
git diff --cached
git commit -m "ci(release): siapkan verifikasi dan build APK GitHub"
git push -u origin chore/step-8-github-release-prep
```

Setelah PR ditinjau dan seluruh acceptance test produksi lulus, merge ke main lalu buat tag:

```bash
git checkout main
git pull origin main
git tag -a v1.0.0 -m "ELVANO STATION v1.0.0"
git push origin v1.0.0
```

Jangan gunakan tag v1.0.0 untuk uji coba workflow. Tag memicu build Firebase production dan memerlukan seluruh Firebase serta signing secrets. Gunakan workflow_dispatch dengan `use_firebase=false` untuk uji build offline.
