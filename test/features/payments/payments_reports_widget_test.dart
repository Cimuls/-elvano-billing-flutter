import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:elvano_billing/core/models/enums.dart';
import 'package:elvano_billing/core/models/transaction_model.dart';
import 'package:elvano_billing/features/payments/presentation/payment_form_sheet.dart';
import 'package:elvano_billing/features/payments/presentation/transaction_detail_sheet.dart';
void main(){
 testWidgets('payment form shows amount and payment methods',(tester)async{
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:PaymentFormSheet(remaining:25000,onSubmit:(a,m,c,r)async{}))));
  expect(find.text('Pembayaran'),findsOneWidget);expect(find.text('CASH'),findsOneWidget);expect(find.text('TRANSFER'),findsOneWidget);
 });
 testWidgets('detail sheet exposes owner actions only when callbacks are supplied',(tester)async{
  final tx=TransactionModel(id:'tx-1',rentalId:'elvano_station',sessionId:'s1',deviceId:'d1',cashierId:'u1',type:TransactionType.initial,method:PaymentMethod.cash,amount:10000,status:TransactionStatus.paid,createdAt:1);
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:TransactionDetailSheet(transaction:tx,onVoid:(){},onRefund:(){ }))));
  expect(find.text('VOID TRANSAKSI'),findsOneWidget);expect(find.text('PROSES REFUND'),findsOneWidget);
 });
}
