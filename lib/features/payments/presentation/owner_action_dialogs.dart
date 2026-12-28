import 'package:flutter/material.dart';
import '../../../core/models/enums.dart';
import '../../../core/utils/elvano_formatters.dart';
class VoidTransactionDialog extends StatefulWidget {
  const VoidTransactionDialog({super.key,required this.onConfirm});
  final Future<void> Function(String pin,String reason) onConfirm;
  @override State<VoidTransactionDialog> createState()=>_VoidTransactionDialogState();
}
class _VoidTransactionDialogState extends State<VoidTransactionDialog>{
  final pin=TextEditingController(),reason=TextEditingController();bool busy=false;
  @override void dispose(){pin.dispose();reason.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>AlertDialog(title:const Text('VOID transaksi?'),content:Column(mainAxisSize:MainAxisSize.min,children:[
    const Text('Status transaksi menjadi VOID untuk audit. Nilai transaksi tidak dihapus.'),
    TextField(controller:reason,decoration:const InputDecoration(labelText:'Alasan (minimal 5 karakter)'),onChanged:(_)=>setState((){})),
    TextField(controller:pin,obscureText:true,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'PIN OWNER'),onChanged:(_)=>setState((){})),
  ]),actions:[
    TextButton(onPressed:busy?null:()=>Navigator.pop(context),child:const Text('BATAL')),
    FilledButton(onPressed:busy||reason.text.trim().length<5||pin.text.isEmpty?null:()async{setState(()=>busy=true);try{await widget.onConfirm(pin.text,reason.text.trim());if(context.mounted)Navigator.pop(context);}finally{if(mounted)setState(()=>busy=false);}},child:Text(busy?'MEMPROSES':'KONFIRMASI VOID')),
  ]);
}
class RefundDialog extends StatefulWidget {
  const RefundDialog({super.key,required this.maxAmount,required this.onConfirm});
  final int maxAmount;
  final Future<void> Function(int amount,PaymentMethod method,String pin,String reason) onConfirm;
  @override State<RefundDialog> createState()=>_RefundDialogState();
}
class _RefundDialogState extends State<RefundDialog>{
  final amount=TextEditingController(),pin=TextEditingController(),reason=TextEditingController();PaymentMethod method=PaymentMethod.cash;bool busy=false;
  @override void dispose(){amount.dispose();pin.dispose();reason.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final value=int.tryParse(amount.text)??0;
    return AlertDialog(title:const Text('Refund pembayaran'),content:Column(mainAxisSize:MainAxisSize.min,children:[
      Text('Maksimal refund ${formatRupiah(widget.maxAmount)}'),
      TextField(controller:amount,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Nominal refund'),onChanged:(_)=>setState((){})),
      DropdownButtonFormField<PaymentMethod>(value:method,items:PaymentMethod.values.map((m)=>DropdownMenuItem(value:m,child:Text(m.name.toUpperCase()))).toList(),onChanged:(m)=>setState(()=>method=m??PaymentMethod.cash)),
      TextField(controller:reason,decoration:const InputDecoration(labelText:'Alasan refund'),onChanged:(_)=>setState((){})),
      TextField(controller:pin,obscureText:true,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'PIN OWNER'),onChanged:(_)=>setState((){})),
    ]),actions:[
      TextButton(onPressed:busy?null:()=>Navigator.pop(context),child:const Text('BATAL')),
      FilledButton(onPressed:busy||value<=0||value>widget.maxAmount||reason.text.trim().length<5||pin.text.isEmpty?null:()async{setState(()=>busy=true);try{await widget.onConfirm(value,method,pin.text,reason.text.trim());if(context.mounted)Navigator.pop(context);}finally{if(mounted)setState(()=>busy=false);}},child:Text(busy?'MEMPROSES':'KONFIRMASI REFUND')),
    ]);
  }
}
