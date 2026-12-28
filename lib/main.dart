import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app.dart';
import 'core/bootstrap/bootstrap.dart';
import 'core/config/app_config.dart';
import 'core/config/firebase_options.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  if(AppConfig.useFirebase)await Firebase.initializeApp(options:ElvanoFirebaseOptions.fromEnvironment());
  await bootstrapLocalStorage();
  runApp(const ProviderScope(child:ElvanoApp()));
}
