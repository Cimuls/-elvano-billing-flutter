import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
class FirebaseSyncTransport {
  FirebaseSyncTransport({FirebaseFirestore? firestore,FirebaseDatabase? database,FirebaseAuth? auth})
    : firestore=firestore??FirebaseFirestore.instance,database=database??FirebaseDatabase.instance,auth=auth??FirebaseAuth.instance;
  final FirebaseFirestore firestore;final FirebaseDatabase database;final FirebaseAuth auth;
  Future<void> apply(String operation,Map<String,dynamic> payload) async {
    switch(operation){
      case 'recordPayment':
      case 'recordRefund': await _record(payload);break;
      case 'voidTransaction': await _void(payload);break;
      default: throw ArgumentError('Unsupported outbox operation: $operation');
    }
  }
  Future<void> _record(Map<String,dynamic> p) async {
    final id=p['transactionId'] as String,sessionId=p['sessionId'] as String;
    final txRef=firestore.collection('transactions').doc(id),sessionRef=firestore.collection('sessions').doc(sessionId);
    await firestore.runTransaction((tx) async {
      final existing=await tx.get(txRef);if(existing.exists)return;
      final session=await tx.get(sessionRef);
      if(!session.exists)throw StateError('Session $sessionId does not exist remotely');
      final deviceId=(session.data()?['deviceId'] as String?)??'unknown';
      final amount=p['amount'] as int;
      final current=(session.data()?['paidAmount'] as int?)??0;
      final total=(session.data()?['totalBill'] as int?)??0;
      if(amount>0&&amount>total-current)throw StateError('Remote balance changed; payment exceeds remaining amount');
      if(amount<0&&-amount>current)throw StateError('Remote paid balance changed; refund exceeds paid amount');
      tx.set(txRef,{'transactionId':id,'idempotencyKey':id,'rentalId':'elvano_station','sessionId':sessionId,'deviceId':deviceId,
        'cashierId':p['cashierId']??auth.currentUser?.uid??'','type':(p['type']??'refund').toString().toUpperCase(),
        'method':(p['method'] as String).toUpperCase(),'amount':amount,'status':'PAID','createdAt':p['createdAt'],
        'notes':p['reason']??p['notes']??'','addedMinutes':p['addedMinutes']??0});
      final next=(current+amount).clamp(0,total).toInt();
      final version=((session.data()?['version'] as int?)??0)+1;
      tx.update(sessionRef,{'paidAmount':next,'paymentStatus':next==0?'UNPAID':(next>=total?'PAID':'PARTIAL'),'updatedAt':DateTime.now().millisecondsSinceEpoch,'version':version});
    });
    await _publishPaymentState(sessionId,id);
  }
  Future<void> _void(Map<String,dynamic> p) async {
    final id=p['transactionId'] as String,sessionId=p['sessionId'] as String;
    await firestore.runTransaction((tx) async {
      final ref=firestore.collection('transactions').doc(id),snap=await tx.get(ref);
      if(!snap.exists)throw StateError('Transaction $id does not exist remotely');
      final status=snap.data()?['status'];
      if(status=='VOID')return;
      if(status!='PAID')throw StateError('Only PAID transactions can be VOID');
      final old=(snap.data()?['notes']??'').toString(),reason=(p['notes']??'').toString();
      tx.update(ref,{'status':'VOID','notes':old.isEmpty?'VOID: $reason':'$old | VOID: $reason','updatedAt':p['updatedAt']});
    });
    final rows=await firestore.collection('transactions').where('sessionId',isEqualTo:sessionId).get();
    final paid=rows.docs.where((d)=>d.data()['status']=='PAID').fold<int>(0,(sum,d)=>sum+((d.data()['amount'] as num?)?.toInt()??0));
    final ref=firestore.collection('sessions').doc(sessionId);
    final snap=await ref.get();
    if(snap.exists){
      final data=snap.data()!;
      final total=(data['totalBill'] as int?)??0;
      final amount=paid.clamp(0,total).toInt();
      final paymentStatus=amount==0?'UNPAID':(amount>=total?'PAID':'PARTIAL');
      final current=(data['paidAmount'] as int?)??0;
      final currentStatus=(data['paymentStatus']??'').toString();
      if(current!=amount||currentStatus!=paymentStatus){
        final version=((data['version'] as int?)??0)+1;
        await ref.update({'paidAmount':amount,'paymentStatus':paymentStatus,'updatedAt':p['updatedAt'],'version':version});
      }
    }
    await _publishPaymentState(sessionId,id);
  }
  Future<void> _publishPaymentState(String sessionId,String commandId) async {
    final snap=await firestore.collection('sessions').doc(sessionId).get();if(!snap.exists)return;
    final data=snap.data()!,sessionStatus=(data['status']??'').toString().toUpperCase();
    if(!['ACTIVE','PAUSED','EXPIRED'].contains(sessionStatus))return;
    final status=(data['paymentStatus']??'UNPAID').toString().toUpperCase();
    final paid=(data['paidAmount'] as num?)?.toInt()??0;
    await database.ref('rentals/elvano_station/live_sessions/$sessionId').update({'paymentStatus':status,'paidAmount':paid,'updatedAt':ServerValue.timestamp});
    await database.ref('rentals/elvano_station/tv_commands/$commandId').set({'type':'SET_PAYMENT_STATUS','sessionId':sessionId,'paymentStatus':status,'paidAmount':paid,'createdAt':ServerValue.timestamp});
  }
}
