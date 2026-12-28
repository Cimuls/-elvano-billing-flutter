import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:elvano_billing/features/payments/presentation/payment_form_sheet.dart';
void main(){
 testWidgets('payment form shows amount and payment methods', (tester) async {
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:PaymentFormSheet(remaining:25000,onSubmit:(a,m,c,r)async{}))));
  expect(find.text('Pembayaran'),findsOneWidget);
  expect(find.text('CASH'),findsOneWidget);
  expect(find.text('TRANSFER'),findsOneWidget);
 });
}
