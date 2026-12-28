import 'package:hive/hive.dart';
import '../../../core/models/enums.dart';
import '../../../core/models/session_model.dart';
class SessionLocalStorage {
  SessionLocalStorage(this.box);
  final Box<dynamic> box;
  static const prefix='session_local_';
  Future<void> save(SessionModel s)=>box.put('$prefix${s.id}',{'id':s.id,'deviceId':s.deviceId,'status':s.status.name,'paymentStatus':s.paymentStatus.name,'totalBill':s.totalBill,'paidAmount':s.paidAmount,'startedAt':s.startedAt,'updatedAt':s.updatedAt,'version':s.version,'syncStatus':s.syncStatus.name});
  List<SessionModel> all()=>box.keys.whereType<String>().where((k)=>k.startsWith(prefix)).map((k){
    final m=Map<String,dynamic>.from(box.get(k) as Map);
    return SessionModel(id:m['id'] as String,deviceId:m['deviceId'] as String,status:SessionStatus.values.byName(m['status'] as String),
      paymentStatus:PaymentStatus.values.byName(m['paymentStatus'] as String),totalBill:m['totalBill'] as int,paidAmount:m['paidAmount'] as int,
      startedAt:m['startedAt'] as int,updatedAt:(m['updatedAt'] as int?)??0,version:(m['version'] as int?)??0,
      syncStatus:SyncStatus.values.byName((m['syncStatus'] as String?)??'pending'));
  }).toList();
  Future<void> markSynced(String id) async {
    for(final s in all()){
      if(s.id==id){await save(SessionModel(id:s.id,deviceId:s.deviceId,status:s.status,paymentStatus:s.paymentStatus,totalBill:s.totalBill,paidAmount:s.paidAmount,startedAt:s.startedAt,updatedAt:s.updatedAt,version:s.version,syncStatus:SyncStatus.synced));return;}
    }
  }
}
