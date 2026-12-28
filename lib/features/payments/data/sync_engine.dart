import 'package:hive/hive.dart';
import 'firebase_sync_transport.dart';
import 'outbox_queue.dart';
class SyncEngine {
  SyncEngine({required this.queue,required this.transport,required this.box});
  final OutboxQueue queue;
  final FirebaseSyncTransport transport;
  final Box<dynamic> box;
  bool _running=false;
  Future<void> flushNow() async {
    if(_running)return;
    _running=true;
    try{
      for(final item in queue.pending()){
        final key='outbox_${item['id']}';
        try{
          await transport.apply(item['operation'] as String,Map<String,dynamic>.from(item['payload'] as Map));
          await box.put(key,{...item,'status':'synced'});
        }catch(error){
          await box.put(key,{...item,'status':'pending','lastError':error.toString()});
          break;
        }
      }
    }finally{_running=false;}
  }
}
