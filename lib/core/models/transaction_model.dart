import 'package:equatable/equatable.dart';
import 'enums.dart';
class TransactionModel extends Equatable {
  const TransactionModel({required this.id, required this.rentalId, required this.sessionId, required this.deviceId, required this.cashierId, required this.type, required this.method, required this.amount, required this.status, required this.createdAt, this.notes = '', this.syncStatus = SyncStatus.pending, this.addedMinutes = 0});
  final String id, rentalId, sessionId, deviceId, cashierId, notes;
  final TransactionType type;
  final PaymentMethod method;
  final int amount, createdAt, addedMinutes;
  final TransactionStatus status;
  final SyncStatus syncStatus;
  @override
  List<Object?> get props => [id, rentalId, sessionId, deviceId, cashierId, type, method, amount, status, createdAt, notes, syncStatus, addedMinutes];
}
