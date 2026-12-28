import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/elvano_theme.dart';
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('ELVANO STATION')),
    body:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Billing Console',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),
      const SizedBox(height:8),const Text('Hybrid offline-first billing',style:TextStyle(color:ElvanoColors.muted)),
      const SizedBox(height:24),
      Card(child:ListTile(leading:const Icon(Icons.receipt_long),title:const Text('Pembayaran & Laporan'),subtitle:const Text('Riwayat transaksi dan laporan harian'),trailing:const Icon(Icons.chevron_right),onTap:()=>context.go('/reports'))),
      if(!AppConfig.useFirebase)Card(child:ListTile(leading:const Icon(Icons.science),title:const Text('Demo pembayaran lokal'),subtitle:const Text('Uji CASH, TRANSFER, QRIS, VOID dan REFUND'),trailing:const Icon(Icons.chevron_right),onTap:()=>context.go('/payments/demo'))),
    ])),
  );
}
