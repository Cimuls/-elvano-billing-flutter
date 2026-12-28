import 'package:equatable/equatable.dart';
import 'enums.dart';
class UserModel extends Equatable {
  const UserModel({required this.uid, required this.name, required this.role, this.pinHash = ''});
  final String uid, name, pinHash;
  final UserRole role;
  @override
  List<Object?> get props => [uid, name, role, pinHash];
}
