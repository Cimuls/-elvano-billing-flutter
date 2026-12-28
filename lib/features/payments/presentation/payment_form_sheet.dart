import 'package:flutter/material.dart';
import '../../../core/models/enums.dart';
import '../../../core/theme/elvano_theme.dart';
import '../../../core/utils/elvano_formatters.dart';
class PaymentFormSheet extends StatefulWidget {
  const PaymentFormSheet({super.key,required this.remaining,required this.onSubmit});
  final int remaining;
  final Future<void> Function(int amount,PaymentMethod method,int cashReceived,String reference) onSubmit;
  @override State<PaymentFormSheet> createState()=>_PaymentFormSheetState();
}
class _PaymentFormSheetState extends State<PaymentFormSheet>{
  final amount=TextEditingController(),cash=TextEditingController(),reference=TextEditingController();
  PaymentMethod method=PaymentMethod.cash;bool saving=false;
  int get value=>int.tryParse(amount.text.replaceAll(RegExp(r'[^0-9]'),''))??0;
  int get received=>int.tryParse(cash.text.replaceAll(RegExp(r'[^0-9]'),''))??0;
  @override void dispose(){amount.dispose();cash.dispose();reference.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Padding(padding:EdgeInsets.fromLTRB(20,20,20,MediaQuery.viewInsetsOf(context).bottom+20),
    child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const Text('Pembayaran',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
      const SizedBox(height:6),Text('Sisa tagihan ${formatRupiah(widget.remaining)}',style:const TextStyle(color:ElvanoColors.muted)),
      const SizedBox(height:16),
      TextField(controller:amount,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Nominal pembayaran',prefixText:'Rp '),onChanged:(_)=>setState((){})),
      Align(alignment:Alignment.centerRight,child:TextButton(onPressed:()=>setState(()=>amount.text=widget.remaining.toString()),child:const Text('BAYAR PENUH'))),
      Wrap(spacing:8,children:[for(final m in PaymentMethod.values)ChoiceChip(label:Text(m.name.toUpperCase()),selected:method==m,onSelected:(_)=>setState(()=>method=m))]),
      if(method==PaymentMethod.cash)...[
        const SizedBox(height:12),
        Wrap(spacing:8,children:[for(final n in [10000,20000,50000,100000])ActionChip(label:Text(formatRupiah(n)),onPressed:()=>setState(()=>cash.text='$n'))]),
        TextField(controller:cash,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Uang diterima',prefixText:'Rp '),onChanged:(_)=>setState((){})),
        const SizedBox(height:8),Text('Kembalian: ${formatRupiah((received-value).clamp(0,1000000000).toInt())}',style:const TextStyle(color:ElvanoColors.lime)),
      ] else TextField(controller:reference,decoration:const InputDecoration(labelText:'Nomor referensi (opsional)')),
      const SizedBox(height:16),
      FilledButton(onPressed:saving||value<=0||value>widget.remaining||(method==PaymentMethod.cash&&received<value)?null:()async{
        setState(()=>saving=true);try{await widget.onSubmit(value,method,received,reference.text);if(context.mounted)Navigator.pop(context);}finally{if(mounted)setState(()=>saving=false);}
      },child:Text(saving?'MENYIMPAN...':'SIMPAN PEMBAYARAN')),
    ]));
}
