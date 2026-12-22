// Firebase settings for the NutriTrack project (nutritrack-2a3c4).
// Same thing `flutterfire configure` would make.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError('NutriTrack is only set up for Android and web.');
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDQqmQ9j5N7A9vkqcu918jRbE55En2aHf4',
    appId: '1:486450755676:web:c5ed0fcf5519f614470e99',
    messagingSenderId: '486450755676',
    projectId: 'nutritrack-2a3c4',
    authDomain: 'nutritrack-2a3c4.firebaseapp.com',
    storageBucket: 'nutritrack-2a3c4.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDQqmQ9j5N7A9vkqcu918jRbE55En2aHf4',
    appId: '1:486450755676:android:5223f31bdfe718ff470e99',
    messagingSenderId: '486450755676',
    projectId: 'nutritrack-2a3c4',
    storageBucket: 'nutritrack-2a3c4.firebasestorage.app',
  );
}
