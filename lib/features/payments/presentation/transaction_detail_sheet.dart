import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/models/enums.dart';
import '../../../core/models/transaction_model.dart';
import '../../../core/utils/elvano_formatters.dart';
import '../domain/receipt_builder.dart';
class TransactionDetailSheet extends StatelessWidget {
  const TransactionDetailSheet({super.key,required this.transaction,this.onVoid,this.onRefund});
  final TransactionModel transaction;
  final VoidCallback? onVoid,onRefund;
  @override Widget build(BuildContext context){
    final t=transaction;
    return SafeArea(child:Padding(padding:const EdgeInsets.all(20),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const Text('Detail Transaksi',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
      const SizedBox(height:12),
      _line('ID transaksi',t.id),_line('Sesi / perangkat','${t.sessionId} / ${t.deviceId}'),
      _line('Kasir',t.cashierId),_line('Waktu','${formatDateIndo(t.createdAt)} ${formatTimeHm(t.createdAt)}'),
      _line('Jenis / metode','${t.type.name} / ${t.method.name}'),
      _line('Nominal',formatRupiah(t.amount)),_line('Status',t.status.name.toUpperCase()),_line('Catatan audit',t.notes),
      const SizedBox(height:12),
      OutlinedButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:buildReceiptText(t))),icon:const Icon(Icons.copy),label:const Text('SALIN STRUK')),
      if(onVoid!=null&&t.status==TransactionStatus.paid&&t.type!=TransactionType.refund)FilledButton.tonal(onPressed:onVoid,child:const Text('VOID TRANSAKSI')),
      if(onRefund!=null&&t.status==TransactionStatus.paid&&t.type!=TransactionType.refund)OutlinedButton(onPressed:onRefund,child:const Text('PROSES REFUND')),
    ])));
  }
  Widget _line(String label,String value)=>Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Row(children:[Expanded(child:Text(label,style:const TextStyle(color:Colors.white60))),Flexible(child:Text(value,textAlign:TextAlign.end))]));
}
