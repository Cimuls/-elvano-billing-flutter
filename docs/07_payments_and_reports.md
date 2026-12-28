# STEP 7 — Pembayaran & Riwayat ELVANO STATION

## Ruang lingkup
Ledger transaksi lokal disimpan di Hive dan menggunakan UUID v4 sebagai idempotency key. Transaksi pembayaran bernilai positif, refund bernilai negatif, dan VOID mempertahankan nilai finansial transaksi sebagai catatan audit. Operasi offline masuk antrean outbox.

## Contoh struk WhatsApp
```
ELVANO STATION
ID: <transaction-uuid>
Sesi: <session-id>
Nominal: Rp20.000
Metode: CASH
Status: PAID
Catatan: Diterima Rp50.000; kembalian Rp30.000
```

## Contoh ringkasan harian
```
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
```

## Alur audit
- VOID hanya OWNER, memerlukan PIN dan alasan minimal 5 karakter.
- VOID mengubah status dan catatan audit saja; nilai, metode, tipe, waktu, sesi, dan kasir tetap.
- Refund adalah transaksi baru bernilai negatif dengan status PAID, bukan penghapusan transaksi.
- Refund hanya OWNER, memerlukan PIN dan alasan, dan tidak melebihi pembayaran bersih sesi.
- CASH menyimpan uang diterima dan kembalian di notes; amount tetap nominal pembayaran.

## Checklist manual
1. Pembayaran tunai tepat menghasilkan kembalian Rp0.
2. Tunai lebih besar menghitung kembalian tanpa mengubah amount.
3. Tunai kurang ditolak.
4. Transfer/QRIS menyimpan referensi.
5. Pembayaran melebihi sisa tagihan ditolak.
6. Kasir tidak dapat VOID/refund.
7. PIN salah atau alasan kurang dari 5 karakter ditolak.
8. OWNER melakukan VOID/refund parsial dan saldo sesi dihitung ulang.

## Batasan saat ini
Repositori dibuat dari nol. Transport Firebase, autentikasi produksi, flavor Android, dan integrasi layar sesi/dashboard lama belum selesai. Rules tidak boleh dipasang di produksi sebelum struktur dokumen user/rental diverifikasi.
