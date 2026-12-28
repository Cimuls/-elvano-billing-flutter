import 'package:hive_flutter/hive_flutter.dart';
import '../config/app_config.dart';
import '../models/device_model.dart';
import '../models/enums.dart';
import '../models/session_model.dart';
import '../security/pin_hasher.dart';
import '../../features/devices/data/device_local_storage.dart';
import '../../features/sessions/data/session_local_storage.dart';
const settingsBoxName='settings_box',devicesBoxName='devices_box',sessionsBoxName='sessions_box',outboxBoxName='outbox_box',transactionsBoxName='transactions_box';
Future<void> bootstrapLocalStorage() async {
  await Hive.initFlutter();
  for(final name in [settingsBoxName,devicesBoxName,sessionsBoxName,outboxBoxName,transactionsBoxName]){
    if(!Hive.isBoxOpen(name))await Hive.openBox<dynamic>(name);
  }
  if(!AppConfig.useFirebase){
    final devices=DeviceLocalStorage(Hive.box<dynamic>(devicesBoxName));
    final sessions=SessionLocalStorage(Hive.box<dynamic>(sessionsBoxName));
    if(devices.all().isEmpty)await devices.save(const DeviceModel(id:'demo_ps4_01',name:'PS4 Demo',consoleType:ConsoleType.ps4));
    if(sessions.all().isEmpty){
      final now=DateTime.now().millisecondsSinceEpoch;
      await sessions.save(SessionModel(id:'demo_session_01',deviceId:'demo_ps4_01',status:SessionStatus.active,paymentStatus:PaymentStatus.unpaid,totalBill:21000,paidAmount:0,startedAt:now,updatedAt:now));
    }
    await Hive.box<dynamic>(settingsBoxName).put('demo_owner_pin_hash',PinHasher.hash('123456',salt:'elvano_station'));
  }
}
