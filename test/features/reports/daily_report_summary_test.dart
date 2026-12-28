import 'package:flutter_test/flutter_test.dart';
import 'package:elvano_billing/core/models/device_model.dart';
import 'package:elvano_billing/core/models/enums.dart';
import 'package:elvano_billing/core/models/session_model.dart';
import 'package:elvano_billing/core/models/transaction_model.dart';
import 'package:elvano_billing/features/reports/domain/daily_report_summary.dart';
void main(){
  test('calculates gross, refund, void, net and receivables for local day',(){
    final day=DateTime(2026,12,28,12);
    final start=DateTime(2026,12,28).millisecondsSinceEpoch;
    TransactionModel tx(String id,int amount,TransactionType type,TransactionStatus status)=>TransactionModel(id:id,rentalId:'elvano_station',sessionId:'s1',deviceId:'d1',cashierId:'u1',type:type,method:PaymentMethod.cash,amount:amount,status:status,createdAt:start+1000);
    final rows=[
      tx('a',20000,TransactionType.initial,TransactionStatus.paid),
      tx('b',-5000,TransactionType.refund,TransactionStatus.paid),
      tx('c',7000,TransactionType.extend,TransactionStatus.voided),
    ];
    final result=DailyReportCalculator.build(day,rows,[const DeviceModel(id:'d1',name:'PS4',consoleType:ConsoleType.ps4)],[const SessionModel(id:'s1',deviceId:'d1',status:SessionStatus.active,paymentStatus:PaymentStatus.partial,totalBill:30000,paidAmount:10000,startedAt: start)]);
    expect(result.totalGrossRevenue,20000);
    expect(result.totalRefunds,5000);
    expect(result.netRevenue,15000);
    expect(result.totalVoidedAmount,7000);
    expect(result.unpaidReceivablesAmount,20000);
  });
}
