import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:elvano_billing/core/models/device_model.dart';
import 'package:elvano_billing/core/models/enums.dart';
import 'package:elvano_billing/core/models/session_model.dart';
import 'package:elvano_billing/core/models/user_model.dart';
import 'package:elvano_billing/core/security/pin_hasher.dart';
import 'package:elvano_billing/features/payments/data/outbox_queue.dart';
import 'package:elvano_billing/features/payments/data/transaction_local_storage.dart';
import 'package:elvano_billing/features/payments/domain/payment_error.dart';
import 'package:elvano_billing/features/payments/domain/payments_repository.dart';
import 'package:elvano_billing/features/sessions/data/session_local_storage.dart';

void main(){
  late Directory dir;
  late Box<dynamic> ledgerBox,outboxBox,sessionBox;
  late TransactionLocalStorage ledger;
  late SessionLocalStorage sessions;
  late Map<String,SessionModel> sessionMap;
  late PaymentsRepository repository;
  const cashier=UserModel(uid:'cashier-1',name:'Kasir',role:UserRole.cashier);
  const owner=UserModel(uid:'owner-1',name:'Owner',role:UserRole.owner);
  const device=DeviceModel(id:'ps4-1',name:'PS4 1',consoleType:ConsoleType.ps4);
  const salt='elvano_station',pin='123456';
  setUp(() async {
    dir=await Directory.systemTemp.createTemp('elvano-test-');
    Hive.init(dir.path);
    ledgerBox=await Hive.openBox<dynamic>('transactions_box');
    outboxBox=await Hive.openBox<dynamic>('outbox_box');
    sessionBox=await Hive.openBox<dynamic>('sessions_box');
    ledger=TransactionLocalStorage(ledgerBox);
    sessions=SessionLocalStorage(sessionBox);
    sessionMap={'s1':const SessionModel(id:'s1',deviceId:'ps4-1',status:SessionStatus.active,paymentStatus:PaymentStatus.unpaid,totalBill:100000,paidAmount:0,startedAt:1)};
    repository=PaymentsRepository(ledger:ledger,outbox:OutboxQueue(outboxBox),sessions:sessionMap,devices:{device.id:device},ownerPinHash:PinHasher.hash(pin,salt:salt),ownerPinSalt:salt,persistSession:sessions.save);
  });
  tearDown(() async {await Hive.close();await dir.delete(recursive:true);});
  test('cash change is notes and transaction id is UUID idempotency key',() async {
    final tx=await repository.submitPayment(sessionId:'s1',cashier:cashier,amount:20000,method:PaymentMethod.cash,type:TransactionType.initial,cashReceived:50000);
    expect(tx.id,hasLength(36));
    expect(tx.notes,contains('kembalian: 30000'));
    expect(tx.amount,20000);
    expect(sessionMap['s1']!.paidAmount,20000);
    expect(sessions.all().single.paidAmount,20000);
  });
  test('rejects overpayment and insufficient cash',() async {
    expect(repository.submitPayment(sessionId:'s1',cashier:cashier,amount:100001,method:PaymentMethod.transfer,type:TransactionType.initial),throwsA(isA<PaymentException>()));
    expect(repository.submitPayment(sessionId:'s1',cashier:cashier,amount:10000,method:PaymentMethod.cash,type:TransactionType.initial,cashReceived:5000),throwsA(isA<PaymentException>()));
  });
  test('cashier cannot void and owner void recalculates paid amount',() async {
    final tx=await repository.submitPayment(sessionId:'s1',cashier:cashier,amount:25000,method:PaymentMethod.qris,type:TransactionType.initial);
    expect(repository.voidTransaction(transactionId:tx.id,actor:cashier,pin:pin,reason:'salah input'),throwsA(isA<PaymentException>()));
    await repository.voidTransaction(transactionId:tx.id,actor:owner,pin:pin,reason:'salah input');
    expect(ledger.byId(tx.id)!.status,TransactionStatus.voided);
    expect(sessionMap['s1']!.paidAmount,0);
  });
  test('refund creates negative PAID ledger row and reduces paid amount',() async {
    await repository.submitPayment(sessionId:'s1',cashier:cashier,amount:40000,method:PaymentMethod.transfer,type:TransactionType.initial);
    final refund=await repository.recordRefund(sessionId:'s1',actor:owner,pin:pin,amount:10000,method:PaymentMethod.cash,reason:'pengembalian');
    expect(refund.amount,-10000);
    expect(refund.status,TransactionStatus.paid);
    expect(sessionMap['s1']!.paidAmount,30000);
  });
}
