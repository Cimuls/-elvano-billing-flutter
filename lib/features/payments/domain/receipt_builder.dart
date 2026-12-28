import '../../../core/models/transaction_model.dart';
import '../../../core/utils/elvano_formatters.dart';
String buildReceiptText(TransactionModel tx) {
  final b=StringBuffer('ELVANO STATION\n');
  b.writeln('ID: ${tx.id}');
  b.writeln('Sesi: ${tx.sessionId}');
  b.writeln('Nominal: ${formatRupiah(tx.amount)}');
  b.writeln('Metode: ${tx.method.name.toUpperCase()}');
  b.writeln('Status: ${tx.status.name.toUpperCase()}');
  b.writeln('Waktu: ${formatDateIndo(tx.createdAt)} ${formatTimeHm(tx.createdAt)}');
  if(tx.notes.isNotEmpty)b.writeln('Catatan: ${tx.notes}');
  return b.toString();
}
