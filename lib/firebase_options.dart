import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD_h1ak8ytUugUZKNyRjj7thq9ThjmP_AM',
    appId: '1:567441310174:android:dacbc2105a79d51d1b1d4f',
    messagingSenderId: '567441310174',
    projectId: 'sur-les-traces-de-la-parole',
    storageBucket: 'sur-les-traces-de-la-parole.firebasestorage.app',
  );
}
