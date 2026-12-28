import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
class OutboxQueue {
  OutboxQueue(this.box);
  final Box<dynamic> box;
  Future<void> enqueue(String operation, Map<String,dynamic> payload) async {
    final id = const Uuid().v4();
    await box.put('outbox_$id', {'id':id,'operation':operation,'payload':payload,'createdAt':DateTime.now().millisecondsSinceEpoch,'status':'pending'});
  }
  List<Map<String,dynamic>> pending() => box.values
      .whereType<Map>().map((e)=>Map<String,dynamic>.from(e))
      .where((e)=>e['status']=='pending').toList()
    ..sort((a,b)=>(a['createdAt'] as int).compareTo(b['createdAt'] as int));
}
