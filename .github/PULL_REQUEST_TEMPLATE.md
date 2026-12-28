## Ringkasan perubahan

Jelaskan tujuan dan hasil perubahan.

## Area terdampak

- [ ] HP Kasir / admin
- [ ] Android TV / tv
- [ ] Pairing / sync
- [ ] Firestore / RTDB rules
- [ ] Pembayaran / laporan
- [ ] Dokumentasi
- [ ] GitHub Actions / release

## Validasi

- [ ] `flutter analyze` lulus
- [ ] `flutter test --reporter expanded` lulus
- [ ] JSON rules/indexes divalidasi bila berubah
- [ ] Tidak ada API key, password, PIN plaintext, Service Account, `key.properties`, atau keystore dalam commit
- [ ] `firestore.rules` dan `database.rules.json` ditinjau bersama bila keduanya berubah
- [ ] Offline-first/outbox diuji bila sync/transaksi berubah
- [ ] Navigasi D-pad TV diuji bila UI TV berubah

## Catatan pengujian manual

Tuliskan perangkat, langkah, dan hasil pengujian.
