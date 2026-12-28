import 'package:uuid/uuid.dart';
import '../../../core/billing/billing_math.dart';
import '../../../core/models/device_model.dart';
import '../../../core/models/enums.dart';
import '../../../core/models/session_model.dart';
import '../../../core/models/transaction_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/security/pin_hasher.dart';
import 'payment_error.dart';
import '../data/outbox_queue.dart';
import '../data/transaction_local_storage.dart';

class PaymentsRepository {
  PaymentsRepository({required this.ledger, required this.outbox, required this.sessions, required this.devices, required this.ownerPinHash, this.ownerPinSalt='elvano_station', this.flushNow});
  final TransactionLocalStorage ledger;
  final OutboxQueue outbox;
  final Map<String,SessionModel> sessions;
  final Map<String,DeviceModel> devices;
  final String ownerPinHash, ownerPinSalt;
  final Future<void> Function()? flushNow;

  Future<TransactionModel> submitPayment({required String sessionId, required UserModel cashier, required int amount, required PaymentMethod method, required TransactionType type, int cashReceived=0, String reference='', int addedMinutes=0}) async {
    final session=sessions[sessionId];
    if(session==null) throw const PaymentException(PaymentErrorCode.notFound);
    if(amount<=0) throw const PaymentException(PaymentErrorCode.invalidAmount);
    if(amount>session.remainingAmount) throw const PaymentException(PaymentErrorCode.overpayment);
    if(method==PaymentMethod.cash && cashReceived<amount) throw const PaymentException(PaymentErrorCode.cashInsufficient);
    final device=devices[session.deviceId];
    if(device==null) throw const PaymentException(PaymentErrorCode.notFound);
    final id=const Uuid().v4(), now=DateTime.now().millisecondsSinceEpoch;
    final notes=method==PaymentMethod.cash ? 'Diterima: $cashReceived; kembalian: ${cashReceived-amount}' : reference.trim();
    final tx=TransactionModel(id:id,rentalId:'elvano_station',sessionId:session.id,deviceId:device.id,cashierId:cashier.uid,type:type,method:method,amount:amount,status:TransactionStatus.paid,createdAt:now,notes:notes,syncStatus:SyncStatus.pending,addedMinutes:addedMinutes);
    await ledger.save(tx);
    final paid=session.paidAmount+amount;
    sessions[sessionId]=SessionModel(id:session.id,deviceId:session.deviceId,status:session.status,paymentStatus:paid>=session.totalBill?PaymentStatus.paid:PaymentStatus.partial,totalBill:session.totalBill,paidAmount:paid,startedAt:session.startedAt,updatedAt:now,version:session.version+1,syncStatus:SyncStatus.pending);
    await outbox.enqueue('recordPayment', {'transactionId':id,'sessionId':sessionId,'amount':amount,'method':method.name,'type':type.name,'cashierId':cashier.uid,'createdAt':now,'idempotencyKey':id});
    await flushNow?.call();
    return tx;
  }

  Future<void> voidTransaction({required String transactionId,required UserModel actor,required String pin,required String reason}) async {
    if(actor.role!=UserRole.owner) throw const PaymentException(PaymentErrorCode.ownerRequired);
    if(reason.trim().length<5) throw const PaymentException(PaymentErrorCode.emptyReason);
    if(!PinHasher.verify(pin,ownerPinHash,salt:ownerPinSalt)) throw const PaymentException(PaymentErrorCode.invalidPin);
    final tx=ledger.byId(transactionId);
    if(tx==null) throw const PaymentException(PaymentErrorCode.notFound);
    if(tx.status==TransactionStatus.voided) throw const PaymentException(PaymentErrorCode.alreadyVoided);
    if(tx.type==TransactionType.refund) throw const PaymentException(PaymentErrorCode.refundNotAllowed);
    final now=DateTime.now().millisecondsSinceEpoch;
    final voided=TransactionModel(id:tx.id,rentalId:tx.rentalId,sessionId:tx.sessionId,deviceId:tx.deviceId,cashierId:tx.cashierId,type:tx.type,method:tx.method,amount:tx.amount,status:TransactionStatus.voided,createdAt:tx.createdAt,notes:'${tx.notes} | VOID: ${reason.trim()}',syncStatus:SyncStatus.pending,addedMinutes:tx.addedMinutes);
    await ledger.save(voided);
    final session=sessions[tx.sessionId];
    if(session!=null){
      final valid=ledger.forSession(tx.sessionId).where((t)=>t.status==TransactionStatus.paid).fold<int>(0,(sum,t)=>sum+t.amount);
      final paid=valid.clamp(0,session.totalBill);
      sessions[tx.sessionId]=SessionModel(id:session.id,deviceId:session.deviceId,status:session.status,paymentStatus:paid==0?PaymentStatus.unpaid:(paid>=session.totalBill?PaymentStatus.paid:PaymentStatus.partial),totalBill:session.totalBill,paidAmount:paid,startedAt:session.startedAt,updatedAt:now,version:session.version+1,syncStatus:SyncStatus.pending);
    }
    await outbox.enqueue('voidTransaction',{'transactionId':tx.id,'sessionId':tx.sessionId,'notes':reason.trim(),'updatedAt':now});
    await flushNow?.call();
  }

  Future<TransactionModel> recordRefund({required String sessionId,required UserModel actor,required String pin,required int amount,required PaymentMethod method,required String reason}) async {
    if(actor.role!=UserRole.owner) throw const PaymentException(PaymentErrorCode.ownerRequired);
    if(reason.trim().length<5) throw const PaymentException(PaymentErrorCode.emptyReason);
    if(!PinHasher.verify(pin,ownerPinHash,salt:ownerPinSalt)) throw const PaymentException(PaymentErrorCode.invalidPin);
    final session=sessions[sessionId];
    if(session==null) throw const PaymentException(PaymentErrorCode.notFound);
    if(amount<=0) throw const PaymentException(PaymentErrorCode.invalidAmount);
    if(amount>session.paidAmount) throw const PaymentException(PaymentErrorCode.exceedsPaidAmount);
    final device=devices[session.deviceId];
    if(device==null) throw const PaymentException(PaymentErrorCode.notFound);
    final now=DateTime.now().millisecondsSinceEpoch,id=const Uuid().v4();
    final tx=TransactionModel(id:id,rentalId:'elvano_station',sessionId:session.id,deviceId:device.id,cashierId:actor.uid,type:TransactionType.refund,method:method,amount:-amount,status:TransactionStatus.paid,createdAt:now,notes:reason.trim(),syncStatus:SyncStatus.pending,addedMinutes:0);
    await ledger.save(tx);
    final paid=(session.paidAmount-amount).clamp(0,session.totalBill);
    sessions[sessionId]=SessionModel(id:session.id,deviceId:session.deviceId,status:session.status,paymentStatus:paid==0?PaymentStatus.unpaid:(paid>=session.totalBill?PaymentStatus.paid:PaymentStatus.partial),totalBill:session.totalBill,paidAmount:paid,startedAt:session.startedAt,updatedAt:now,version:session.version+1,syncStatus:SyncStatus.pending);
    await outbox.enqueue('recordRefund',{'transactionId':id,'sessionId':sessionId,'amount':-amount,'method':method.name,'reason':reason.trim(),'idempotencyKey':id,'createdAt':now});
    await flushNow?.call();
    return tx;
  }
}
