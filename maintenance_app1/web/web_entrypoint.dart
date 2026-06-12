// web/web_entrypoint.dart
// Point d'entrée Flutter Web — initialise Firebase avant runApp()

import "package:firebase_core/firebase_core.dart";
import 'package:flutter/material.dart';
import 'package:maintenance_app/firebase_options.dart';
import 'package:maintenance_app/main.dart' as app;

Future<void> main() async {
  // 1️⃣  Binding Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // 2️⃣  Initialisation Firebase (SDK Dart Web)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 3️⃣  Lance l'application
  app.main();
}
