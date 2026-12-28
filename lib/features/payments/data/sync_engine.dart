import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hive/hive.dart';
import 'firebase_sync_transport.dart';
import 'outbox_queue.dart';
import 'transaction_local_storage.dart';
import '../../sessions/data/session_local_storage.dart';
class SyncEngine {
  SyncEngine({required this.queue,required this.transport,required this.box,required this.ledger,required this.sessions});
  final OutboxQueue queue;final FirebaseSyncTransport transport;final Box<dynamic> box;
  final TransactionLocalStorage ledger;final SessionLocalStorage sessions;
  bool _running=false;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  void startConnectivityListener(){
    _connectivitySubscription??=Connectivity().onConnectivityChanged.listen((results){
      if(results.any((r)=>r!=ConnectivityResult.none))unawaited(flushNow());
    });
    unawaited(flushNow());
  }
  Future<void> dispose() async {await _connectivitySubscription?.cancel();_connectivitySubscription=null;}
  Future<void> flushNow() async {
    if(_running)return;_running=true;
    try{
      for(final item in queue.pending()){
        final key='outbox_${item['id']}';
        try{
          await transport.apply(item['operation'] as String,Map<String,dynamic>.from(item['payload'] as Map));
          final payload=Map<String,dynamic>.from(item['payload'] as Map);
          final transactionId=payload['transactionId'] as String?,sessionId=payload['sessionId'] as String?;
          if(transactionId!=null)await ledger.markSynced(transactionId);
          if(sessionId!=null)await sessions.markSynced(sessionId);
          await box.put(key,{...item,'status':'synced'});
        }catch(error){
          await box.put(key,{...item,'status':'pending','lastError':error.toString()});break;
        }
      }
    }finally{_running=false;}
  }
}
