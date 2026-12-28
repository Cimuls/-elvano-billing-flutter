import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/models/transaction_model.dart';
import '../../../core/utils/elvano_formatters.dart';
class TransactionDetailSheet extends StatelessWidget {
  const TransactionDetailSheet({super.key,required this.transaction,this.onVoid});
  final TransactionModel transaction;
  final VoidCallback? onVoid;
  @override Widget build(BuildContext context){
    final t=transaction;
    final receipt='ELVANO STATION\\nID: ${t.id}\\nSesi: ${t.sessionId}\\nNominal: ${formatRupiah(t.amount)}\\nMetode: ${t.method.name.toUpperCase()}\\nStatus: ${t.status.name.toUpperCase()}\\nCatatan: ${t.notes}';
    return SafeArea(child:Padding(padding:const EdgeInsets.all(20),child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const Text('Detail Transaksi',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
      const SizedBox(height:12),
      _line('ID transaksi',t.id),_line('Sesi / perangkat','${t.sessionId} / ${t.deviceId}'),
      _line('Kasir',t.cashierId),_line('Waktu',formatDateIndo(t.createdAt)+' '+formatTimeHm(t.createdAt)),
      _line('Jenis / metode','${t.type.name} / ${t.method.name}'),
      _line('Nominal',formatRupiah(t.amount)),_line('Status',t.status.name.toUpperCase()),_line('Catatan audit',t.notes),
      const SizedBox(height:12),
      OutlinedButton.icon(onPressed:()=>Clipboard.setData(ClipboardData(text:receipt)),icon:const Icon(Icons.copy),label:const Text('SALIN STRUK')),
      if(onVoid!=null&&t.status.name=='paid'&&t.type.name!='refund')FilledButton.tonal(onPressed:onVoid,child:const Text('VOID TRANSAKSI')),
    ])));
  }
  Widget _line(String label,String value)=>Padding(padding:const EdgeInsets.symmetric(vertical:4),child:Row(children:[Expanded(child:Text(label,style:const TextStyle(color:Colors.white60))),Flexible(child:Text(value,textAlign:TextAlign.end))]));
}
