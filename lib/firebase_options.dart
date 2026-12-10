// Firebase settings for the nutritrack-app project (nutritrack-app-adf85).
// These values identify the project; they are not secret. Access to data is
// controlled by firestore.rules on the server.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.windows:
        return windows;
      default:
        throw UnsupportedError(
          'Firebase is set up for Android, Web and Windows only.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyC1lFJ00ZtwxqC52S1nYDsXJ6L7ciPK3ys',
    appId: '1:61886695409:web:b694647b9c4f8fb5c26650',
    messagingSenderId: '61886695409',
    projectId: 'nutritrack-app-adf85',
    authDomain: 'nutritrack-app-adf85.firebaseapp.com',
    storageBucket: 'nutritrack-app-adf85.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC1lFJ00ZtwxqC52S1nYDsXJ6L7ciPK3ys',
    appId: '1:61886695409:android:4b0888183a9b7cd7c26650',
    messagingSenderId: '61886695409',
    projectId: 'nutritrack-app-adf85',
    storageBucket: 'nutritrack-app-adf85.firebasestorage.app',
  );

  // Windows desktop uses the web app's settings.
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyC1lFJ00ZtwxqC52S1nYDsXJ6L7ciPK3ys',
    appId: '1:61886695409:web:b694647b9c4f8fb5c26650',
    messagingSenderId: '61886695409',
    projectId: 'nutritrack-app-adf85',
    authDomain: 'nutritrack-app-adf85.firebaseapp.com',
    storageBucket: 'nutritrack-app-adf85.firebasestorage.app',
  );
}
