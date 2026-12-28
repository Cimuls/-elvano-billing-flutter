import 'package:hive/hive.dart';
import '../../../core/models/enums.dart';
import '../../../core/models/transaction_model.dart';
class TransactionLocalStorage {
  TransactionLocalStorage(this.box);
  final Box<dynamic> box;
  static const _prefix='ledger_tx_';
  Future<void> save(TransactionModel tx)=>box.put('$_prefix${tx.id}',_toMap(tx));
  Future<void> saveAll(Iterable<TransactionModel> rows) async {
    await box.putAll({for(final tx in rows)'$_prefix${tx.id}':_toMap(tx)});
  }
  List<TransactionModel> all()=>box.keys.whereType<String>().where((k)=>k.startsWith(_prefix))
    .map((k)=>_fromMap(Map<String,dynamic>.from(box.get(k) as Map))).toList()
    ..sort((a,b)=>b.createdAt.compareTo(a.createdAt));
  List<TransactionModel> range(int startMs,int endMs)=>all().where((t)=>t.createdAt>=startMs&&t.createdAt<=endMs).toList();
  List<TransactionModel> forSession(String id)=>all().where((t)=>t.sessionId==id).toList();
  TransactionModel? byId(String id){final v=box.get('$_prefix$id');return v==null?null:_fromMap(Map<String,dynamic>.from(v as Map));}
  Future<void> markSynced(String id) async {
    final t=byId(id);if(t==null)return;
    await save(TransactionModel(id:t.id,rentalId:t.rentalId,sessionId:t.sessionId,deviceId:t.deviceId,cashierId:t.cashierId,type:t.type,method:t.method,amount:t.amount,status:t.status,createdAt:t.createdAt,notes:t.notes,syncStatus:SyncStatus.synced,addedMinutes:t.addedMinutes));
  }
  Future<void> mergeRemote(Iterable<TransactionModel> remote) async {
    for(final tx in remote){final local=byId(tx.id);if(local!=null&&local.syncStatus!=SyncStatus.synced)continue;await save(tx);}
  }
  Map<String,dynamic> _toMap(TransactionModel t)=>{'id':t.id,'rentalId':t.rentalId,'sessionId':t.sessionId,'deviceId':t.deviceId,'cashierId':t.cashierId,'type':t.type.name,'method':t.method.name,'amount':t.amount,'status':t.status.name,'createdAt':t.createdAt,'notes':t.notes,'syncStatus':t.syncStatus.name,'addedMinutes':t.addedMinutes};
  TransactionModel _fromMap(Map<String,dynamic> m)=>TransactionModel(
    id:m['id'] as String,rentalId:m['rentalId'] as String,sessionId:m['sessionId'] as String,deviceId:m['deviceId'] as String,cashierId:m['cashierId'] as String,
    type:TransactionType.values.byName(m['type'] as String),method:PaymentMethod.values.byName(m['method'] as String),amount:m['amount'] as int,
    status:TransactionStatus.values.byName(m['status'] as String),createdAt:m['createdAt'] as int,notes:(m['notes'] as String?)??'',
    syncStatus:SyncStatus.values.byName((m['syncStatus'] as String?)??'pending'),addedMinutes:(m['addedMinutes'] as int?)??0);
}
