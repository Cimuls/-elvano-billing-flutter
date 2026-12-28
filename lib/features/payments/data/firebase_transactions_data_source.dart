import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/enums.dart';
import '../../../core/models/session_model.dart';
import '../../../core/models/transaction_model.dart';
class FirebaseTransactionsDataSource {
  FirebaseTransactionsDataSource({FirebaseFirestore? firestore,this.rentalId='elvano_station'})
    : firestore=firestore??FirebaseFirestore.instance;
  final FirebaseFirestore firestore;final String rentalId;
  CollectionReference<Map<String,dynamic>> get _transactions=>firestore.collection('transactions');
  Stream<List<TransactionModel>> watchRange(int startMs,int endMs)=>_transactions
    .where('rentalId',isEqualTo:rentalId)
    .where('createdAt',isGreaterThanOrEqualTo:startMs)
    .where('createdAt',isLessThanOrEqualTo:endMs)
    .orderBy('createdAt',descending:true)
    .snapshots().map((s)=>s.docs.map((d)=>_transaction(d.id,d.data())).toList());
  Future<List<TransactionModel>> fetchSession(String sessionId) async {
    final s=await _transactions.where('rentalId',isEqualTo:rentalId).where('sessionId',isEqualTo:sessionId).orderBy('createdAt',descending:true).get();
    return s.docs.map((d)=>_transaction(d.id,d.data())).toList();
  }
  Future<TransactionModel?> fetchById(String id) async {
    final d=await _transactions.doc(id).get();
    return d.exists?_transaction(d.id,d.data()!):null;
  }
  Future<List<SessionModel>> fetchOpenSessions() async {
    final s=await firestore.collection('sessions').where('status',whereIn:['ACTIVE','PAUSED','EXPIRED']).get();
    return s.docs.map((d){
      final m=d.data();
      return SessionModel(id:d.id,deviceId:(m['deviceId']??'').toString(),
        status:SessionStatus.values.byName((m['status'] as String).toLowerCase()),
        paymentStatus:PaymentStatus.values.byName(((m['paymentStatus']??'UNPAID') as String).toLowerCase()),
        totalBill:(m['totalBill'] as num?)?.toInt()??0,paidAmount:(m['paidAmount'] as num?)?.toInt()??0,
        startedAt:(m['startedAt'] as num?)?.toInt()??0,updatedAt:(m['updatedAt'] as num?)?.toInt()??0,
        version:(m['version'] as num?)?.toInt()??0,syncStatus:SyncStatus.synced);
    }).where((s)=>s.totalBill>s.paidAmount).toList();
  }
  TransactionModel _transaction(String id,Map<String,dynamic> m)=>TransactionModel(
    id:id,rentalId:(m['rentalId']??rentalId).toString(),sessionId:(m['sessionId']??'').toString(),
    deviceId:(m['deviceId']??'').toString(),cashierId:(m['cashierId']??'').toString(),
    type:TransactionType.values.byName((m['type'] as String).toLowerCase()),
    method:PaymentMethod.values.byName((m['method'] as String).toLowerCase()),
    amount:(m['amount'] as num?)?.toInt()??0,
    status:(m['status'] as String).toUpperCase()=='VOID'?TransactionStatus.voided:TransactionStatus.paid,
    createdAt:(m['createdAt'] as num?)?.toInt()??0,notes:(m['notes']??'').toString(),
    syncStatus:SyncStatus.synced,addedMinutes:(m['addedMinutes'] as num?)?.toInt()??0);
}
