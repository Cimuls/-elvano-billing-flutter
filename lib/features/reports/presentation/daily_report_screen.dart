import 'package:flutter/material.dart';
import '../../../core/theme/elvano_theme.dart';
class DailyReportScreen extends StatelessWidget {
  const DailyReportScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Laporan Harian')),
    body: const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('Ledger lokal dan laporan harian akan tampil setelah data transaksi tersedia.', textAlign: TextAlign.center, style: TextStyle(color: ElvanoColors.muted)))),
  );
}
