import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

class FirebaseSyncTransport {
  FirebaseSyncTransport({FirebaseFirestore? firestore,FirebaseDatabase? database})
    : firestore=firestore??FirebaseFirestore.instance,database=database??FirebaseDatabase.instance;
  final FirebaseFirestore firestore;
  final FirebaseDatabase database;
  Future<void> apply(String operation,Map<String,dynamic> payload) async {
    switch(operation){
      case 'recordPayment':
      case 'recordRefund':
        await _record(payload);
      case 'voidTransaction':
        await _void(payload);
      default:
        throw ArgumentError('Unsupported outbox operation: $operation');
    }
  }
  Future<void> _record(Map<String,dynamic> p) async {
    final id=p['transactionId'] as String;
    final txRef=firestore.collection('transactions').doc(id);
    final sessionId=p['sessionId'] as String;
    final sessionRef=firestore.collection('sessions').doc(sessionId);
    await firestore.runTransaction((tx) async {
      final existing=await tx.get(txRef);
      if(existing.exists)return;
      final session=await tx.get(sessionRef);
      final deviceId=(session.data()?['deviceId'] as String?)??'unknown';
      final amount=p['amount'] as int;
      tx.set(txRef,{
        'transactionId':id,'idempotencyKey':id,'rentalId':'elvano_station',
        'sessionId':sessionId,'deviceId':deviceId,'cashierId':p['cashierId']??'',
        'type':(p['type']??'refund').toString().toUpperCase(),
        'method':(p['method'] as String).toUpperCase(),'amount':amount,
        'status':'PAID','createdAt':p['createdAt'],'notes':p['reason']??p['notes']??'',
        'addedMinutes':p['addedMinutes']??0,
      });
      if(session.exists){
        final current=(session.data()?['paidAmount'] as int?)??0;
        final total=(session.data()?['totalBill'] as int?)??0;
        final next=(current+amount).clamp(0,total).toInt();
        tx.update(sessionRef,{'paidAmount':next,'paymentStatus':next==0?'UNPAID':(next>=total?'PAID':'PARTIAL'),'updatedAt':DateTime.now().millisecondsSinceEpoch});
      }
    });
    await _publishPaymentState(sessionId);
  }
  Future<void> _void(Map<String,dynamic> p) async {
    final id=p['transactionId'] as String;
    final sessionId=p['sessionId'] as String;
    await firestore.collection('transactions').doc(id).update({
      'status':'VOID','notes':p['notes'],'updatedAt':p['updatedAt'],
    });
    final rows=await firestore.collection('transactions').where('sessionId',isEqualTo:sessionId).get();
    final paid=rows.docs.where((d)=>d.data()['status']=='PAID').fold<int>(0,(sum,d)=>sum+((d.data()['amount'] as num?)?.toInt()??0));
    final session=firestore.collection('sessions').doc(sessionId);
    final snap=await session.get();
    if(snap.exists){
      final total=(snap.data()?['totalBill'] as int?)??0;
      final amount=paid.clamp(0,total).toInt();
      await session.update({'paidAmount':amount,'paymentStatus':amount==0?'UNPAID':(amount>=total?'PAID':'PARTIAL'),'updatedAt':p['updatedAt']});
    }
    await _publishPaymentState(sessionId);
  }
  Future<void> _publishPaymentState(String sessionId) async {
    final snap=await firestore.collection('sessions').doc(sessionId).get();
    if(!snap.exists)return;
    final data=snap.data()!;
    final status=(data['paymentStatus']??'UNPAID').toString();
    final paid=(data['paidAmount'] as num?)?.toInt()??0;
    await database.ref('rentals/elvano_station/live_sessions/$sessionId').update({'paymentStatus':status,'paidAmount':paid,'updatedAt':ServerValue.timestamp});
    await database.ref('rentals/elvano_station/tv_commands').push().set({
      'type':'SET_PAYMENT_STATUS','sessionId':sessionId,'paymentStatus':status,'paidAmount':paid,'createdAt':ServerValue.timestamp,
    });
  }
}
