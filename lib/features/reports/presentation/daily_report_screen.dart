import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import '../../../core/bootstrap/bootstrap.dart';
import '../../../core/models/enums.dart';
import '../../../core/theme/elvano_theme.dart';
import '../../../core/utils/elvano_formatters.dart';
import '../../devices/data/device_local_storage.dart';
import '../../payments/data/transaction_local_storage.dart';
import '../../payments/presentation/transaction_detail_sheet.dart';
import '../../sessions/data/session_local_storage.dart';
import '../domain/daily_report_summary.dart';
class DailyReportScreen extends StatefulWidget {
  const DailyReportScreen({super.key});
  @override State<DailyReportScreen> createState()=>_DailyReportScreenState();
}
class _DailyReportScreenState extends State<DailyReportScreen>{
  DateTime selected=DateTime.now();PaymentMethod? methodFilter;
  @override Widget build(BuildContext context){
    final ledger=TransactionLocalStorage(Hive.box<dynamic>(transactionsBoxName));
    final rows=ledger.all();
    final devices=DeviceLocalStorage(Hive.box<dynamic>(devicesBoxName)).all();
    final sessions=SessionLocalStorage(Hive.box<dynamic>(sessionsBoxName)).all().where((s)=>[SessionStatus.active,SessionStatus.paused,SessionStatus.expired].contains(s.status)).toList();
    final summary=DailyReportCalculator.build(selected,rows,devices,sessions);
    final visible=rows.where((t)=>t.createdAt>=summary.dateStartMs&&t.createdAt<=summary.dateEndMs&&(methodFilter==null||t.method==methodFilter)).toList();
    return Scaffold(appBar:AppBar(title:const Text('Laporan Harian'),actions:[IconButton(onPressed:()=>setState(()=>selected=DateTime.now()),icon:const Icon(Icons.today))]),
      body:RefreshIndicator(onRefresh:()async=>setState((){}),child:ListView(padding:const EdgeInsets.all(16),children:[
        OutlinedButton.icon(onPressed:()async{final d=await showDatePicker(context:context,initialDate:selected,firstDate:DateTime(2020),lastDate:DateTime(2100));if(d!=null)setState(()=>selected=d);},icon:const Icon(Icons.calendar_month),label:Text(formatDateShort(selected.millisecondsSinceEpoch))),
        const SizedBox(height:12),
        Card(child:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('PENDAPATAN BERSIH',style:TextStyle(color:ElvanoColors.muted,letterSpacing:1)),
          const SizedBox(height:8),Text(formatRupiah(summary.netRevenue),style:const TextStyle(fontSize:30,fontWeight:FontWeight.bold,color:ElvanoColors.lime)),
          const SizedBox(height:16),_metric('Pendapatan kotor',formatRupiah(summary.totalGrossRevenue)),
          _metric('Refund',formatRupiah(summary.totalRefunds)),_metric('VOID (audit)',formatRupiah(summary.totalVoidedAmount)),
          _metric('Transaksi dibayar','${summary.paidTransactionCount}'),_metric('Refund count','${summary.refundCount}'),
          _metric('VOID count','${summary.voidedCount}'),_metric('Menunggu sinkronisasi','${summary.pendingSyncCount}'),
        ]))),
        const SizedBox(height:12),const Text('METODE PEMBAYARAN',style:TextStyle(color:ElvanoColors.muted,fontWeight:FontWeight.bold)),
        for(final m in PaymentMethod.values)Card(child:ListTile(title:Text(m.name.toUpperCase()),subtitle:Text('Transaksi: ${summary.byPaymentMethod[m]?.count??0}'),trailing:Text(formatRupiah(summary.byPaymentMethod[m]?.net??0)))),
        const SizedBox(height:12),Card(child:ListTile(title:const Text('Piutang sesi aktif'),subtitle:Text('${summary.unpaidSessionsCount} sesi belum lunas'),trailing:Text(formatRupiah(summary.unpaidReceivablesAmount)))),
        const SizedBox(height:12),const Text('PENDAPATAN PER KONSOL',style:TextStyle(color:ElvanoColors.muted,fontWeight:FontWeight.bold)),
        for(final entry in summary.byConsoleType.entries)Card(child:ListTile(title:Text(entry.key.name.toUpperCase()),trailing:Text(formatRupiah(entry.value)))),
        const SizedBox(height:12),const Text('PENDAPATAN PER UNIT',style:TextStyle(color:ElvanoColors.muted,fontWeight:FontWeight.bold)),
        for(final entry in summary.byDevice)Card(child:ListTile(title:Text((devices.where((d)=>d.id==entry.deviceId).isEmpty?entry.deviceId:devices.firstWhere((d)=>d.id==entry.deviceId).name)),trailing:Text(formatRupiah(entry.net)))),
        const SizedBox(height:12),const Text('RINGKASAN JENIS TRANSAKSI',style:TextStyle(color:ElvanoColors.muted,fontWeight:FontWeight.bold)),
        for(final type in TransactionType.values)Card(child:ListTile(title:Text(type.name.toUpperCase()),trailing:Text(formatRupiah(summary.byTransactionType[type]??0)))),
        const SizedBox(height:12),
        FilledButton.icon(onPressed:()=>showDialog<void>(context:context,builder:(_)=>AlertDialog(title:const Text('Ringkasan WhatsApp'),content:SingleChildScrollView(child:Text(summary.toWhatsAppText(selected))),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('TUTUP')),FilledButton.icon(onPressed:(){Clipboard.setData(ClipboardData(text:summary.toWhatsAppText(selected)));Navigator.pop(context);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Ringkasan disalin')));},icon:const Icon(Icons.copy),label:const Text('SALIN'))])),icon:const Icon(Icons.share),label:const Text('LIHAT RINGKASAN WHATSAPP')),
        const SizedBox(height:20),const Text('RIWAYAT TRANSAKSI',style:TextStyle(color:ElvanoColors.muted,fontWeight:FontWeight.bold)),
        Wrap(spacing:8,children:[FilterChip(label:const Text('SEMUA'),selected:methodFilter==null,onSelected:(_)=>setState(()=>methodFilter=null)),for(final m in PaymentMethod.values)FilterChip(label:Text(m.name.toUpperCase()),selected:methodFilter==m,onSelected:(_)=>setState(()=>methodFilter=m))]),
        for(final tx in visible)Card(child:ListTile(onTap:()=>showModalBottomSheet<void>(context:context,isScrollControlled:true,builder:(_)=>TransactionDetailSheet(transaction:tx)),title:Text('${tx.type.name.toUpperCase()} • ${tx.method.name.toUpperCase()}'),subtitle:Text('${tx.sessionId} • ${formatTimeHm(tx.createdAt)} • ${tx.status.name.toUpperCase()}'),trailing:Text(formatRupiah(tx.amount),style:TextStyle(decoration:tx.status==TransactionStatus.voided?TextDecoration.lineThrough:null)))),
      ])));
  }
  Widget _metric(String label,String value)=>Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Row(children:[Expanded(child:Text(label,style:const TextStyle(color:ElvanoColors.muted))),Text(value)]));
}
