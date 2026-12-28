import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../../core/bootstrap/bootstrap.dart';
import '../../../core/models/device_model.dart';
import '../../../core/models/enums.dart';
import '../../../core/models/session_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/security/pin_hasher.dart';
import '../../../core/theme/elvano_theme.dart';
import '../../../core/utils/elvano_formatters.dart';
import '../../auth/data/auth_repository.dart';
import '../../devices/data/device_local_storage.dart';
import '../../sessions/data/session_local_storage.dart';
import '../data/outbox_queue.dart';
import '../data/transaction_local_storage.dart';
import '../domain/payments_repository.dart';
import 'payment_form_sheet.dart';
import 'transaction_detail_sheet.dart';
import 'owner_action_dialogs.dart';
class DemoPaymentScreen extends StatefulWidget {
  const DemoPaymentScreen({super.key});
  @override State<DemoPaymentScreen> createState()=>_DemoPaymentScreenState();
}
class _DemoPaymentScreenState extends State<DemoPaymentScreen>{
  late final TransactionLocalStorage ledger;late final SessionLocalStorage sessionStore;
  late final Map<String,SessionModel> sessions;late final Map<String,DeviceModel> devices;
  late final PaymentsRepository repository;late final UserModel cashier,owner;
  static const salt='elvano_station';
  @override void initState(){
    super.initState();
    ledger=TransactionLocalStorage(Hive.box<dynamic>(transactionsBoxName));
    sessionStore=SessionLocalStorage(Hive.box<dynamic>(sessionsBoxName));
    sessions={for(final s in sessionStore.all())s.id:s};
    devices={for(final d in DeviceLocalStorage(Hive.box<dynamic>(devicesBoxName)).all())d.id:d};
    cashier=const UserModel(uid:'demo-cashier',name:'Kasir Demo',role:UserRole.cashier);
    owner=const UserModel(uid:'demo-owner',name:'Owner Demo',role:UserRole.owner);
    final pinHash=Hive.box<dynamic>(settingsBoxName).get('demo_owner_pin_hash') as String? ?? PinHasher.hash('123456',salt:salt);
    final auth=AuthRepository(currentUser:UserModel(uid:owner.uid,name:owner.name,role:owner.role,pinHash:pinHash),pinSalt:salt);
    repository=PaymentsRepository(ledger:ledger,outbox:OutboxQueue(Hive.box<dynamic>(outboxBoxName)),sessions:sessions,devices:devices,ownerPinHash:pinHash,ownerPinSalt:salt,authRepository:auth,persistSession:sessionStore.save);
  }
  @override Widget build(BuildContext context){
    final session=sessions['demo_session_01'];
    final device=session==null?null:devices[session.deviceId];
    final transactions=ledger.all().where((t)=>t.sessionId=='demo_session_01').toList();
    return Scaffold(appBar:AppBar(title:const Text('Demo Pembayaran')),body:ListView(padding:const EdgeInsets.all(16),children:[
      Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(device?.name??'Perangkat demo',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
        const SizedBox(height:8),Text('Sesi: ${session?.id??'-'}'),Text('Total tagihan: ${formatRupiah(session?.totalBill??0)}'),
        Text('Sudah dibayar: ${formatRupiah(session?.paidAmount??0)}'),
        Text('Sisa: ${formatRupiah(session?.remainingAmount??0)}',style:const TextStyle(color:ElvanoColors.lime,fontSize:20,fontWeight:FontWeight.bold)),
        const SizedBox(height:12),
        FilledButton.icon(onPressed:session==null||session.remainingAmount==0?null:()=>showModalBottomSheet<void>(context:context,isScrollControlled:true,builder:(_)=>PaymentFormSheet(remaining:session.remainingAmount,onSubmit:(amount,method,cash,ref)async{
          await repository.submitPayment(sessionId:session.id,cashier:cashier,amount:amount,method:method,type:transactions.isEmpty?TransactionType.initial:TransactionType.settlement,cashReceived:cash,reference:ref);
          if(mounted)setState((){});
        })),icon:const Icon(Icons.payments),label:const Text('CATAT PEMBAYARAN')),
      ]))),
      const SizedBox(height:16),const Text('LEDGER TRANSAKSI',style:TextStyle(fontWeight:FontWeight.bold)),
      if(transactions.isEmpty)const Padding(padding:EdgeInsets.all(20),child:Text('Belum ada transaksi.')),
      for(final tx in transactions)Card(child:ListTile(
        title:Text('${tx.type.name.toUpperCase()} • ${tx.method.name.toUpperCase()}'),
        subtitle:Text('${formatTimeHm(tx.createdAt)} • ${tx.status.name.toUpperCase()}'),
        trailing:Text(formatRupiah(tx.amount),style:TextStyle(decoration:tx.status==TransactionStatus.voided?TextDecoration.lineThrough:null)),
        onTap:()=>showModalBottomSheet<void>(context:context,isScrollControlled:true,builder:(sheetContext)=>TransactionDetailSheet(transaction:tx,
          onVoid:tx.status==TransactionStatus.paid?(){showDialog<void>(context:sheetContext,builder:(_)=>VoidTransactionDialog(onConfirm:(pin,reason)async{
            await repository.voidTransaction(transactionId:tx.id,actor:owner,pin:pin,reason:reason);if(mounted)setState((){});
          }));}:null,
          onRefund:tx.status==TransactionStatus.paid&&tx.type!=TransactionType.refund&&session!=null?(){showDialog<void>(context:sheetContext,builder:(_)=>RefundDialog(maxAmount:session.paidAmount,onConfirm:(amount,method,pin,reason)async{
            await repository.recordRefund(sessionId:session.id,actor:owner,pin:pin,amount:amount,method:method,reason:reason);if(mounted)setState((){});
          }));}:null,
        )),
      )),
      const SizedBox(height:12),const Text('PIN OWNER DEMO: 123456',style:TextStyle(color:Colors.white54)),
      const Text('Data ini hanya contoh lokal. Jangan gunakan PIN demo untuk operasional.',style:TextStyle(color:Colors.orangeAccent)),
    ]));
  }
}
