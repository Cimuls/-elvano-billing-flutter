import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app.dart';
import 'core/bootstrap/bootstrap.dart';
import 'core/config/app_config.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if(AppConfig.useFirebase) await Firebase.initializeApp();
  await bootstrapLocalStorage();
  runApp(const ProviderScope(child: ElvanoApp()));
}
