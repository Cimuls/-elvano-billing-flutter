import 'package:uuid/uuid.dart';
import '../../../core/models/device_model.dart';
import '../../../core/models/enums.dart';
import '../../../core/models/session_model.dart';
import '../../../core/models/transaction_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/security/pin_hasher.dart';
import '../../auth/data/auth_repository.dart';
import 'payment_error.dart';
import '../data/outbox_queue.dart';
import '../data/transaction_local_storage.dart';
class PaymentsRepository {
  PaymentsRepository({required this.ledger,required this.outbox,required this.sessions,required this.devices,required this.ownerPinHash,this.ownerPinSalt='elvano_station',this.authRepository,this.flushNow,this.persistSession});
  final TransactionLocalStorage ledger;final OutboxQueue outbox;
  final Map<String,SessionModel> sessions;final Map<String,DeviceModel> devices;
  final String ownerPinHash,ownerPinSalt;
  final AuthRepository? authRepository;
  final Future<void> Function()? flushNow;
  final Future<void> Function(SessionModel session)? persistSession;
  bool _verifyOwnerPin(String pin)=>authRepository?.verifyPin(pin)??PinHasher.verify(pin,ownerPinHash,salt:ownerPinSalt);
  Future<TransactionModel> submitPayment({required String sessionId,required UserModel cashier,required int amount,required PaymentMethod method,required TransactionType type,int cashReceived=0,String reference='',int addedMinutes=0}) async {
    final s=sessions[sessionId];if(s==null)throw const PaymentException(PaymentErrorCode.notFound);
    if(type==TransactionType.refund)throw const PaymentException(PaymentErrorCode.refundNotAllowed);
    if(amount<=0)throw const PaymentException(PaymentErrorCode.invalidAmount);
    if(amount>s.remainingAmount)throw const PaymentException(PaymentErrorCode.overpayment);
    if(method==PaymentMethod.cash&&cashReceived<amount)throw const PaymentException(PaymentErrorCode.cashInsufficient);
    final d=devices[s.deviceId];if(d==null)throw const PaymentException(PaymentErrorCode.notFound);
    final id=const Uuid().v4(),now=DateTime.now().millisecondsSinceEpoch;
    final notes=method==PaymentMethod.cash?'Diterima: $cashReceived; kembalian: ${cashReceived-amount}':reference.trim();
    final tx=TransactionModel(id:id,rentalId:'elvano_station',sessionId:s.id,deviceId:d.id,cashierId:cashier.uid,type:type,method:method,amount:amount,status:TransactionStatus.paid,createdAt:now,notes:notes,syncStatus:SyncStatus.pending,addedMinutes:addedMinutes);
    await ledger.save(tx);
    final paid=s.paidAmount+amount;
    final updated=SessionModel(id:s.id,deviceId:s.deviceId,status:s.status,paymentStatus:paid>=s.totalBill?PaymentStatus.paid:PaymentStatus.partial,totalBill:s.totalBill,paidAmount:paid,startedAt:s.startedAt,updatedAt:now,version:s.version+1,syncStatus:SyncStatus.pending);
    sessions[sessionId]=updated;await persistSession?.call(updated);
    await outbox.enqueue('recordPayment',{'transactionId':id,'sessionId':sessionId,'amount':amount,'method':method.name,'type':type.name,'cashierId':cashier.uid,'createdAt':now,'idempotencyKey':id,'notes':notes,'addedMinutes':addedMinutes});
    await flushNow?.call();return tx;
  }
  Future<void> voidTransaction({required String transactionId,required UserModel actor,required String pin,required String reason}) async {
    if(actor.role!=UserRole.owner)throw const PaymentException(PaymentErrorCode.ownerRequired);
    if(reason.trim().length<5)throw const PaymentException(PaymentErrorCode.emptyReason);
    if(!_verifyOwnerPin(pin))throw const PaymentException(PaymentErrorCode.invalidPin);
    final tx=ledger.byId(transactionId);if(tx==null)throw const PaymentException(PaymentErrorCode.notFound);
    if(tx.status==TransactionStatus.voided)throw const PaymentException(PaymentErrorCode.alreadyVoided);
    if(tx.type==TransactionType.refund)throw const PaymentException(PaymentErrorCode.refundNotAllowed);
    final now=DateTime.now().millisecondsSinceEpoch;
    await ledger.save(TransactionModel(id:tx.id,rentalId:tx.rentalId,sessionId:tx.sessionId,deviceId:tx.deviceId,cashierId:tx.cashierId,type:tx.type,method:tx.method,amount:tx.amount,status:TransactionStatus.voided,createdAt:tx.createdAt,notes:'${tx.notes} | VOID: ${reason.trim()}',syncStatus:SyncStatus.pending,addedMinutes:tx.addedMinutes));
    final s=sessions[tx.sessionId];
    if(s!=null){
      final sum=ledger.forSession(tx.sessionId).where((t)=>t.status==TransactionStatus.paid).fold<int>(0,(v,t)=>v+t.amount);
      final paid=sum.clamp(0,s.totalBill).toInt();
      final updated=SessionModel(id:s.id,deviceId:s.deviceId,status:s.status,paymentStatus:paid==0?PaymentStatus.unpaid:(paid>=s.totalBill?PaymentStatus.paid:PaymentStatus.partial),totalBill:s.totalBill,paidAmount:paid,startedAt:s.startedAt,updatedAt:now,version:s.version+1,syncStatus:SyncStatus.pending);
      sessions[tx.sessionId]=updated;await persistSession?.call(updated);
    }
    await outbox.enqueue('voidTransaction',{'transactionId':tx.id,'sessionId':tx.sessionId,'notes':reason.trim(),'updatedAt':now});
    await flushNow?.call();
  }
  Future<TransactionModel> recordRefund({required String sessionId,required UserModel actor,required String pin,required int amount,required PaymentMethod method,required String reason}) async {
    if(actor.role!=UserRole.owner)throw const PaymentException(PaymentErrorCode.ownerRequired);
    if(reason.trim().length<5)throw const PaymentException(PaymentErrorCode.emptyReason);
    if(!_verifyOwnerPin(pin))throw const PaymentException(PaymentErrorCode.invalidPin);
    final s=sessions[sessionId];if(s==null)throw const PaymentException(PaymentErrorCode.notFound);
    if(amount<=0)throw const PaymentException(PaymentErrorCode.invalidAmount);
    if(amount>s.paidAmount)throw const PaymentException(PaymentErrorCode.exceedsPaidAmount);
    final d=devices[s.deviceId];if(d==null)throw const PaymentException(PaymentErrorCode.notFound);
    final now=DateTime.now().millisecondsSinceEpoch,id=const Uuid().v4();
    final tx=TransactionModel(id:id,rentalId:'elvano_station',sessionId:s.id,deviceId:d.id,cashierId:actor.uid,type:TransactionType.refund,method:method,amount:-amount,status:TransactionStatus.paid,createdAt:now,notes:reason.trim(),syncStatus:SyncStatus.pending,addedMinutes:0);
    await ledger.save(tx);
    final paid=(s.paidAmount-amount).clamp(0,s.totalBill).toInt();
    final updated=SessionModel(id:s.id,deviceId:s.deviceId,status:s.status,paymentStatus:paid==0?PaymentStatus.unpaid:(paid>=s.totalBill?PaymentStatus.paid:PaymentStatus.partial),totalBill:s.totalBill,paidAmount:paid,startedAt:s.startedAt,updatedAt:now,version:s.version+1,syncStatus:SyncStatus.pending);
    sessions[sessionId]=updated;await persistSession?.call(updated);
    await outbox.enqueue('recordRefund',{'transactionId':id,'sessionId':sessionId,'amount':-amount,'method':method.name,'reason':reason.trim(),'idempotencyKey':id,'createdAt':now,'cashierId':actor.uid,'type':TransactionType.refund.name});
    await flushNow?.call();return tx;
  }
}
