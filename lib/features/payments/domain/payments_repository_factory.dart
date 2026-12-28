import 'package:hive/hive.dart';
import '../../../core/bootstrap/bootstrap.dart';
import '../../../core/config/app_config.dart';
import '../../../core/models/user_model.dart';
import '../../devices/data/device_local_storage.dart';
import '../../sessions/data/session_local_storage.dart';
import '../data/firebase_sync_transport.dart';
import '../data/outbox_queue.dart';
import '../data/sync_engine.dart';
import '../data/transaction_local_storage.dart';
import 'payments_repository.dart';
class PaymentsRepositoryFactory {
  static PaymentsRepository create({required UserModel currentUser,required String ownerPinHash}) {
    final transactionBox=Hive.box<dynamic>(transactionsBoxName);
    final sessionBox=Hive.box<dynamic>(sessionsBoxName);
    final deviceBox=Hive.box<dynamic>(devicesBoxName);
    final outboxBox=Hive.box<dynamic>(outboxBoxName);
    final ledger=TransactionLocalStorage(transactionBox);
    final sessionStore=SessionLocalStorage(sessionBox);
    final sessions={for(final s in sessionStore.all())s.id:s};
    final devices={for(final d in DeviceLocalStorage(deviceBox).all())d.id:d};
    final queue=OutboxQueue(outboxBox);
    final sync=AppConfig.useFirebase?SyncEngine(
      queue:queue,
      transport:FirebaseSyncTransport(),
      box:outboxBox,
      ledger:ledger,
      sessions:sessionStore,
    ):null;
    return PaymentsRepository(
      ledger:ledger,
      outbox:queue,
      sessions:sessions,
      devices:devices,
      ownerPinHash:ownerPinHash,
      flushNow:sync?.flushNow,
      persistSession:sessionStore.save,
    );
  }
}
