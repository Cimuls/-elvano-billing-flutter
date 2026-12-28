import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../../core/bootstrap/bootstrap.dart';
import '../../../core/models/enums.dart';
import '../../../core/theme/elvano_theme.dart';
import '../../../core/utils/elvano_formatters.dart';
import '../../payments/data/transaction_local_storage.dart';
import '../domain/daily_report_summary.dart';
class DailyReportScreen extends StatefulWidget {
  const DailyReportScreen({super.key});
  @override State<DailyReportScreen> createState()=>_DailyReportScreenState();
}
class _DailyReportScreenState extends State<DailyReportScreen>{
  DateTime selected=DateTime.now();
  @override Widget build(BuildContext context){
    final ledger=TransactionLocalStorage(Hive.box<dynamic>(transactionsBoxName));
    final rows=ledger.all();
    final summary=DailyReportCalculator.build(selected,rows,[],[]);
    return Scaffold(
      appBar:AppBar(title:const Text('Laporan Harian'),actions:[IconButton(onPressed:()=>setState(()=>selected=DateTime.now()),icon:const Icon(Icons.today))]),
      body:RefreshIndicator(onRefresh:()async=>setState((){}),child:ListView(padding:const EdgeInsets.all(16),children:[
        OutlinedButton.icon(onPressed:()async{final d=await showDatePicker(context:context,initialDate:selected,firstDate:DateTime(2020),lastDate:DateTime(2100));if(d!=null)setState(()=>selected=d);},icon:const Icon(Icons.calendar_month),label:Text(formatDateShort(selected.millisecondsSinceEpoch))),
        const SizedBox(height:12),
        Card(child:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('PENDAPATAN BERSIH',style:TextStyle(color:ElvanoColors.muted,letterSpacing:1)),
          const SizedBox(height:8),Text(formatRupiah(summary.netRevenue),style:const TextStyle(fontSize:30,fontWeight:FontWeight.bold,color:ElvanoColors.lime)),
          const SizedBox(height:16),_metric('Pendapatan kotor',formatRupiah(summary.totalGrossRevenue)),
          _metric('Refund',formatRupiah(summary.totalRefunds)),_metric('VOID (audit)',formatRupiah(summary.totalVoidedAmount)),
          _metric('Transaksi dibayar','${summary.paidTransactionCount}'),
          _metric('Menunggu sinkronisasi','${summary.pendingSyncCount}'),
        ]))),
        const SizedBox(height:12),const Text('METODE PEMBAYARAN',style:TextStyle(color:ElvanoColors.muted,fontWeight:FontWeight.bold)),
        for(final method in PaymentMethod.values)Card(child:ListTile(title:Text(method.name.toUpperCase()),trailing:Text(formatRupiah(summary.byPaymentMethod[method]?.net??0)))),
        const SizedBox(height:12),
        Card(child:ListTile(title:const Text('Piutang sesi aktif'),subtitle:Text('${summary.unpaidSessionsCount} sesi belum lunas'),trailing:Text(formatRupiah(summary.unpaidReceivablesAmount)))),
        const SizedBox(height:12),
        FilledButton.icon(onPressed:()=>showDialog<void>(context:context,builder:(_)=>AlertDialog(title:const Text('Ringkasan WhatsApp'),content:SingleChildScrollView(child:Text(summary.toWhatsAppText(selected))),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('TUTUP'))])),icon:const Icon(Icons.share),label:const Text('LIHAT RINGKASAN WHATSAPP')),
        const SizedBox(height:20),const Text('RIWAYAT TRANSAKSI',style:TextStyle(color:ElvanoColors.muted,fontWeight:FontWeight.bold)),
        for(final tx in rows.where((t)=>t.createdAt>=summary.dateStartMs&&t.createdAt<=summary.dateEndMs))
          Card(child:ListTile(title:Text('${tx.type.name.toUpperCase()} • ${tx.method.name.toUpperCase()}'),subtitle:Text('${tx.sessionId} • ${formatTimeHm(tx.createdAt)} • ${tx.status.name.toUpperCase()}'),trailing:Text(formatRupiah(tx.amount),style:TextStyle(decoration:tx.status==TransactionStatus.voided?TextDecoration.lineThrough:null)))),
      ])),
    );
  }
  Widget _metric(String label,String value)=>Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Row(children:[Expanded(child:Text(label,style:const TextStyle(color:ElvanoColors.muted))),Text(value)]));
}
