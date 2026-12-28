# STEP 7 — Pembayaran & Riwayat ELVANO STATION

## Implementasi yang tersedia
- Ledger transaksi lokal Hive dengan UUID v4 sebagai idempotency key.
- Pembayaran positif, refund negatif, VOID sebagai status audit tanpa menghapus nominal.
- Antrean outbox FIFO, transport Firestore, update sesi, dan perintah status pembayaran ke Realtime Database untuk sesi aktif/paused/expired.
- Kalkulator laporan harian, ringkasan WhatsApp, filter metode, piutang sesi terbuka, dan ledger lokal.
- Dua flavor Android: admin portrait dan tv landscape.

## Contoh struk WhatsApp
ELVANO STATION
ID: <transaction-uuid>
Sesi: <session-id>
Nominal: Rp20.000
Metode: CASH
Status: PAID
Catatan: Diterima Rp50.000; kembalian Rp30.000

## Contoh ringkasan harian
LAPORAN ELVANO STATION
Sen, 28 Des 2026
Pendapatan kotor: Rp250.000
Refund: Rp20.000
VOID (audit): Rp7.000
Pendapatan bersih: Rp230.000
CASH: Rp180.000
TRANSFER: Rp30.000
QRIS: Rp20.000
Piutang: Rp45.000 (2 sesi)

## Audit
- VOID hanya OWNER, membutuhkan PIN dan alasan minimal 5 karakter. Remote update dibatasi pada status, notes, updatedAt.
- Refund adalah transaksi baru bernilai negatif dengan status PAID; hanya OWNER, PIN, alasan, dan dibatasi saldo paidAmount.
- CASH menyimpan uang diterima/kembalian di notes; amount tetap nominal tagihan.
- Rules mengizinkan pembuatan refund oleh staff terautentikasi; pembatasan OWNER ditegakkan di repository/UI. Rules membatasi VOID ke OWNER.

## Pengujian manual
1. Tunai tepat dan tunai lebih bayar menghasilkan kembalian benar.
2. Tunai kurang ditolak.
3. Transfer/QRIS menyimpan referensi.
4. Nominal lebih dari sisa tagihan ditolak.
5. Kasir tidak dapat VOID/refund.
6. PIN salah atau alasan pendek ditolak.
7. VOID mengembalikan saldo sesi dan mempertahankan catatan audit.
8. Refund parsial mengurangi paidAmount dan menambah transaksi negatif.
9. Matikan jaringan, lakukan pembayaran, sambungkan kembali, pastikan outbox tersinkron sekali.
10. Pastikan TV client menerima SET_PAYMENT_STATUS saat sesi aktif.

## Konfigurasi Firebase
Default USE_FIREBASE=false mempertahankan mode lokal. Untuk mengaktifkan Firebase, sediakan dart-defines USE_FIREBASE=true, FIREBASE_API_KEY, FIREBASE_APP_ID, FIREBASE_MESSAGING_SENDER_ID, FIREBASE_PROJECT_ID, dan FIREBASE_DATABASE_URL. Deploy firestore.rules dan firestore.indexes.json hanya setelah path dokumen role dan koleksi sessions di proyek Firebase diverifikasi.

## Batasan yang belum tervalidasi
Repositori asal kosong sehingga tidak ada model/screen STEP 1–6 untuk diintegrasikan. Firebase schema dan RTDB path saat ini adalah baseline implementasi yang perlu dicocokkan dengan proyek Firebase nyata. Flutter SDK tidak tersedia pada sesi implementasi ini; flutter pub get, flutter analyze, flutter test, dan build Android belum dijalankan. Wrapper scripts/JAR Gradle standar Flutter masih perlu dihasilkan oleh Flutter SDK sebelum build.
