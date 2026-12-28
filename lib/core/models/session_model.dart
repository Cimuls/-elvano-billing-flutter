import 'package:equatable/equatable.dart';
import 'enums.dart';
class SessionModel extends Equatable {
  const SessionModel({required this.id, required this.deviceId, required this.status, required this.paymentStatus, required this.totalBill, required this.paidAmount, required this.startedAt, this.updatedAt = 0, this.version = 0, this.syncStatus = SyncStatus.synced});
  final String id, deviceId;
  final SessionStatus status;
  final PaymentStatus paymentStatus;
  final int totalBill, paidAmount, startedAt, updatedAt, version;
  final SyncStatus syncStatus;
  int get remainingAmount => (totalBill - paidAmount).clamp(0, totalBill).toInt();
  @override List<Object?> get props => [id, deviceId, status, paymentStatus, totalBill, paidAmount, startedAt, updatedAt, version, syncStatus];
}
