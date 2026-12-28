import 'package:hive/hive.dart';
import '../../../core/models/device_model.dart';
import '../../../core/models/enums.dart';
class DeviceLocalStorage {
  DeviceLocalStorage(this.box);
  final Box<dynamic> box;
  static const prefix='device_local_';
  Future<void> save(DeviceModel d)=>box.put('$prefix${d.id}',{'id':d.id,'name':d.name,'consoleType':d.consoleType.name,'isOnline':d.isOnline});
  List<DeviceModel> all()=>box.keys.whereType<String>().where((k)=>k.startsWith(prefix)).map((k){
    final m=Map<String,dynamic>.from(box.get(k) as Map);
    return DeviceModel(id:m['id'] as String,name:m['name'] as String,consoleType:ConsoleType.values.byName(m['consoleType'] as String),isOnline:(m['isOnline'] as bool?)??false);
  }).toList();
}
