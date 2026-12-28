import 'package:hive/hive.dart';
import '../../../core/bootstrap/bootstrap.dart';
import '../../../core/config/app_config.dart';
import '../../../core/models/enums.dart';
import '../../../core/models/user_model.dart';
import '../../auth/data/auth_repository.dart';
import '../../devices/data/device_local_storage.dart';
import '../../sessions/data/session_local_storage.dart';
import '../data/firebase_sync_transport.dart';
import '../data/outbox_queue.dart';
import '../data/sync_engine.dart';
import '../data/transaction_local_storage.dart';
import 'payments_repository.dart';
class PaymentsRepositoryFactory {
  static PaymentsRepository create({required String ownerPinHash}) {
    final transactionBox=Hive.box<dynamic>(transactionsBoxName),sessionBox=Hive.box<dynamic>(sessionsBoxName);
    final deviceBox=Hive.box<dynamic>(devicesBoxName),outboxBox=Hive.box<dynamic>(outboxBoxName);
    final ledger=TransactionLocalStorage(transactionBox),sessionStore=SessionLocalStorage(sessionBox);
    final sessions={for(final s in sessionStore.all())s.id:s};
    final devices={for(final d in DeviceLocalStorage(deviceBox).all())d.id:d};
    final queue=OutboxQueue(outboxBox);
    final sync=AppConfig.useFirebase?SyncEngine(queue:queue,transport:FirebaseSyncTransport(),box:outboxBox,ledger:ledger,sessions:sessionStore):null;
    sync?.startConnectivityListener();
    final owner=UserModel(uid:'owner-pin-verifier',name:'Owner PIN verifier',role:UserRole.owner,pinHash:ownerPinHash);
    final auth=AuthRepository(currentUser:owner,pinSalt:'elvano_station');
    return PaymentsRepository(ledger:ledger,outbox:queue,sessions:sessions,devices:devices,ownerPinHash:ownerPinHash,authRepository:auth,flushNow:sync?.flushNow,persistSession:sessionStore.save);
  }
}
