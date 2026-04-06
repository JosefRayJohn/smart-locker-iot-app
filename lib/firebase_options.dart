// Generated from android/app/google-services.json — run `flutterfire configure`
// to add iOS, Web, or other platforms with their own app IDs.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return linux;
      default:
        return android;
    }
  }

  /// Android — from `android/app/google-services.json`
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCmKcOXUgHBm8tOh971e7FxDosE1JSRvrA',
    appId: '1:197879474636:android:f25cfa1029fcc1762ed569',
    messagingSenderId: '197879474636',
    projectId: 'loginsignup-b1e5a',
    storageBucket: 'loginsignup-b1e5a.firebasestorage.app',
  );

  /// Add an iOS app in Firebase Console, then run `flutterfire configure`.
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCmKcOXUgHBm8tOh971e7FxDosE1JSRvrA',
    appId: '1:197879474636:ios:placeholder',
    messagingSenderId: '197879474636',
    projectId: 'loginsignup-b1e5a',
    storageBucket: 'loginsignup-b1e5a.firebasestorage.app',
    iosBundleId: 'com.example.vaultify',
  );

  static const FirebaseOptions macos = ios;

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCmKcOXUgHBm8tOh971e7FxDosE1JSRvrA',
    appId: '1:197879474636:web:placeholder',
    messagingSenderId: '197879474636',
    projectId: 'loginsignup-b1e5a',
    authDomain: 'loginsignup-b1e5a.firebaseapp.com',
    storageBucket: 'loginsignup-b1e5a.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCmKcOXUgHBm8tOh971e7FxDosE1JSRvrA',
    appId: '1:197879474636:android:f25cfa1029fcc1762ed569',
    messagingSenderId: '197879474636',
    projectId: 'loginsignup-b1e5a',
    storageBucket: 'loginsignup-b1e5a.firebasestorage.app',
  );

  static const FirebaseOptions linux = windows;
}
