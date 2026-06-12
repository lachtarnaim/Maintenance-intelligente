// lib/firebase_options.dart
import "package:firebase_core/firebase_core.dart" show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'Plateforme non supportée. Utilisez flutterfire configure.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD1KJUop94abIAGXs3Vi614Paokb_qTtgE',
    authDomain: 'maintenance-rhennouch.firebaseapp.com',
    projectId: 'maintenance-rhennouch',
    storageBucket: 'maintenance-rhennouch.firebasestorage.app',
    messagingSenderId: '827505781323',
    appId: '1:827505781323:web:ffffbe698c6d94bc42bbce',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD1KJUop94abIAGXs3Vi614Paokb_qTtgE',
    appId: '1:827505781323:android:0f8f8e8e8e8e8e8e',
    messagingSenderId: '827505781323',
    projectId: 'maintenance-rhennouch',
    storageBucket: 'maintenance-rhennouch.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyD1KJUop94abIAGXs3Vi614Paokb_qTtgE',
    appId: '1:827505781323:ios:VOTRE_IOS_APP_ID',
    messagingSenderId: '827505781323',
    projectId: 'maintenance-rhennouch',
    storageBucket: 'maintenance-rhennouch.firebasestorage.app',
    iosBundleId: 'com.rhennouch.maintenanceApp',
  );
}
