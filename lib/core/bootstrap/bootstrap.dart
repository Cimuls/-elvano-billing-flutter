import 'package:hive_flutter/hive_flutter.dart';
const settingsBoxName = 'settings_box';
const devicesBoxName = 'devices_box';
const sessionsBoxName = 'sessions_box';
const outboxBoxName = 'outbox_box';
const transactionsBoxName = 'transactions_box';
Future<void> bootstrapLocalStorage() async {
  await Hive.initFlutter();
  for (final name in [settingsBoxName, devicesBoxName, sessionsBoxName, outboxBoxName, transactionsBoxName]) {
    if (!Hive.isBoxOpen(name)) await Hive.openBox<dynamic>(name);
  }
}
