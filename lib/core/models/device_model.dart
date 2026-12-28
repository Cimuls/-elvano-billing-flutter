import 'package:equatable/equatable.dart';
import 'enums.dart';
class DeviceModel extends Equatable {
  const DeviceModel({required this.id, required this.name, required this.consoleType, this.isOnline = false});
  final String id, name;
  final ConsoleType consoleType;
  final bool isOnline;
  int get hourlyRate => switch (consoleType) { ConsoleType.ps3 => 5000, ConsoleType.ps4 || ConsoleType.steamDeck => 7000 };
  @override
  List<Object?> get props => [id, name, consoleType, isOnline];
}
