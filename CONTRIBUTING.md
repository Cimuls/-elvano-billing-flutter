# Panduan Kontribusi ELVANO STATION

## Conventional Commits

Format wajib: `<type>(<scope>): <ringkasan singkat imperatif>`.

| Type | Tujuan |
|---|---|
| feat | Fitur baru |
| fix | Perbaikan bug |
| docs | Dokumentasi |
| chore | Pemeliharaan konfigurasi |
| refactor | Perubahan struktur tanpa mengubah perilaku |
| test | Pengujian |
| ci | Workflow/otomasi |
| perf | Optimasi performa |
| style | Format/gaya tanpa perubahan logika |

Scope yang disarankan: `admin`, `tv`, `pairing`, `auth`, `sync`, `sessions`, `payments`, `reports`, `alerts`, `standby`, `rules`, `theme`, `ci`, `docs`.

## Contoh history STEP 1–8

| Tahap | Commit |
|---|---|
| STEP 1 | `feat(theme): siapkan fondasi tema ELVANO STATION` |
| STEP 2 | `feat(pairing): tambahkan alur pairing perangkat` |
| STEP 3 | `feat(sessions): bangun pengelolaan sesi konsol` |
| STEP 4 | `feat(sync): tambahkan sinkronisasi dua perangkat` |
| STEP 5 | `feat(alerts): tambahkan peringatan waktu sesi` |
| STEP 6 | `feat(standby): siapkan tampilan standby TV` |
| STEP 7 | `feat(payments): tambahkan ledger pembayaran dan laporan` |
| STEP 8 | `ci(release): siapkan verifikasi dan build APK GitHub` |

Contoh di atas adalah pola penamaan commit, bukan bukti seluruh implementasi STEP 1–6 tersedia di repository saat ini.

## Strategi branch

- `main`: branch stabil.
- `feat/*`: fitur baru.
- `fix/*`: perbaikan.
- `chore/*`: konfigurasi/pemeliharaan.
- `docs/*`: dokumentasi.

Kerjakan pada branch terpisah, jalankan verifikasi, lalu ajukan Pull Request ke `main`. Hindari force-push pada branch bersama.

## Semantic Versioning dan tag

- `v0.1.0-alpha`: uji awal.
- `v1.0.0`: rilis stabil pertama setelah acceptance test produksi lulus.
- `v1.0.1`: patch kompatibel.

Tag rilis yang sudah dipublikasikan tidak boleh dipindah atau dipakai ulang. Sertakan checksum APK pada release notes.

## Workflow dari HP Android

1. Edit file melalui Acode.
2. Tinjau diff, commit, dan push ke branch kerja.
3. Tinjau perubahan/PR melalui GitHub Mobile.
4. Jalankan **Build Release APKs** dari tab Actions.
5. Unduh artifact, cocokkan SHA-256, lalu uji APK pada HP dan TV sebelum operasional.

Jangan pernah menaruh secret pada file yang di-commit.
