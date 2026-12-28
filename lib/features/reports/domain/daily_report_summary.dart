import 'package:equatable/equatable.dart';
import '../../../core/models/device_model.dart';
import '../../../core/models/enums.dart';
import '../../../core/models/session_model.dart';
import '../../../core/models/transaction_model.dart';
import '../../../core/utils/elvano_formatters.dart';
class MethodBreakdown extends Equatable {
  const MethodBreakdown({this.gross = 0, this.refund = 0, this.net = 0, this.count = 0});
  final int gross, refund, net, count;
  @override
  List<Object?> get props => [gross, refund, net, count];
}
class DeviceBreakdown extends Equatable {
  const DeviceBreakdown(this.deviceId, this.net);
  final String deviceId;
  final int net;
  @override
  List<Object?> get props => [deviceId, net];
}
class DailyReportSummary extends Equatable {
  const DailyReportSummary({required this.dateStartMs, required this.dateEndMs, required this.totalGrossRevenue, required this.totalRefunds, required this.netRevenue, required this.totalVoidedAmount, required this.paidTransactionCount, required this.refundCount, required this.voidedCount, required this.pendingSyncCount, required this.byPaymentMethod, required this.byConsoleType, required this.byDevice, required this.unpaidReceivablesAmount, required this.unpaidSessionsCount});
  final int dateStartMs, dateEndMs, totalGrossRevenue, totalRefunds, netRevenue, totalVoidedAmount;
  final int paidTransactionCount, refundCount, voidedCount, pendingSyncCount, unpaidReceivablesAmount, unpaidSessionsCount;
  final Map<PaymentMethod, MethodBreakdown> byPaymentMethod;
  final Map<ConsoleType, int> byConsoleType;
  final List<DeviceBreakdown> byDevice;
  String toWhatsAppText(DateTime date) {
    final b = StringBuffer('LAPORAN ELVANO STATION\\n${formatDateIndo(dateStartMs)}\\n\\n');
    b.writeln('Pendapatan kotor: ${formatRupiah(totalGrossRevenue)}');
    b.writeln('Refund: ${formatRupiah(totalRefunds)}');
    b.writeln('VOID (audit): ${formatRupiah(totalVoidedAmount)}');
    b.writeln('Pendapatan bersih: ${formatRupiah(netRevenue)}');
    for (final method in PaymentMethod.values) {
      final item = byPaymentMethod[method] ?? const MethodBreakdown();
      b.writeln('${method.name.toUpperCase()}: ${formatRupiah(item.net)}');
    }
    b.writeln('Piutang: ${formatRupiah(unpaidReceivablesAmount)} ($unpaidSessionsCount sesi)');
    if (pendingSyncCount > 0) b.writeln('Menunggu sinkronisasi: $pendingSyncCount');
    return b.toString();
  }
  @override
  List<Object?> get props => [dateStartMs, dateEndMs, totalGrossRevenue, totalRefunds, netRevenue, totalVoidedAmount, paidTransactionCount, refundCount, voidedCount, pendingSyncCount, byPaymentMethod, byConsoleType, byDevice, unpaidReceivablesAmount, unpaidSessionsCount];
}
abstract final class DailyReportCalculator {
  static DailyReportSummary build(DateTime date, List<TransactionModel> transactions, List<DeviceModel> devices, List<SessionModel> openSessions) {
    final start = startOfLocalDayMs(date), end = endOfLocalDayMs(date);
    final rows = transactions.where((t) => t.createdAt >= start && t.createdAt <= end).toList();
    var gross = 0, refunds = 0, voided = 0, paidCount = 0, refundCount = 0, voidCount = 0, pending = 0;
    final methods = <PaymentMethod, MethodBreakdown>{};
    final deviceNet = <String, int>{};
    for (final t in rows) {
      if (t.syncStatus != SyncStatus.synced) pending++;
      if (t.status == TransactionStatus.voided) { voided += t.amount.abs(); voidCount++; continue; }
      if (t.type == TransactionType.refund) {
        refunds += t.amount.abs(); refundCount++;
        final old = methods[t.method] ?? const MethodBreakdown();
        methods[t.method] = MethodBreakdown(gross: old.gross, refund: old.refund + t.amount.abs(), net: old.net + t.amount, count: old.count + 1);
        deviceNet[t.deviceId] = (deviceNet[t.deviceId] ?? 0) + t.amount;
      } else if (t.amount > 0) {
        gross += t.amount; paidCount++;
        final old = methods[t.method] ?? const MethodBreakdown();
        methods[t.method] = MethodBreakdown(gross: old.gross + t.amount, refund: old.refund, net: old.net + t.amount, count: old.count + 1);
        deviceNet[t.deviceId] = (deviceNet[t.deviceId] ?? 0) + t.amount;
      }
    }
    final consoleNet = <ConsoleType, int>{};
    for (final d in devices) { consoleNet[d.consoleType] = (consoleNet[d.consoleType] ?? 0) + (deviceNet[d.id] ?? 0); }
    final sortedDevices = deviceNet.entries.map((e) => DeviceBreakdown(e.key, e.value)).toList()..sort((a,b) => b.net.compareTo(a.net));
    final receivable = openSessions.fold<int>(0, (sum,s) => sum + ((s.totalBill - s.paidAmount).clamp(0, s.totalBill)).toInt());
    return DailyReportSummary(dateStartMs: start, dateEndMs: end, totalGrossRevenue: gross, totalRefunds: refunds, netRevenue: gross - refunds, totalVoidedAmount: voided, paidTransactionCount: paidCount, refundCount: refundCount, voidedCount: voidCount, pendingSyncCount: pending, byPaymentMethod: methods, byConsoleType: consoleNet, byDevice: sortedDevices, unpaidReceivablesAmount: receivable, unpaidSessionsCount: openSessions.where((s) => s.totalBill > s.paidAmount).length);
  }
}
