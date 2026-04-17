/// Firebase configuration for multiple platforms
/// Generated from Firebase Console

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
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // Web configuration
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBBhbkzOQz60EB31yaU4y8kENjH1k_9BRE',
    appId: '1:668063776884:web:13487ba66b78fa8ce1d121',
    messagingSenderId: '668063776884',
    projectId: 'datingtp-25ee1',
    authDomain: 'datingtp-25ee1.firebaseapp.com',
    storageBucket: 'datingtp-25ee1.firebasestorage.app',
    measurementId: 'G-TMEG9CY8X0',
  );

  // Android configuration (google-services.json'dan)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAD94qEdDIyV-lQHNqZ6iKgVd1PHUCldGk',
    appId: '1:668063776884:android:939b751b13db372ee1d121',
    messagingSenderId: '668063776884',
    projectId: 'datingtp-25ee1',
    storageBucket: 'datingtp-25ee1.firebasestorage.app',
  );

  // iOS configuration (GoogleService-Info.plist'ten)
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBBhbkzOQz60EB31yaU4y8kENjH1k_9BRE',
    appId: '1:668063776884:ios:YOUR_IOS_APP_ID', // GoogleService-Info.plist'ten al
    messagingSenderId: '668063776884',
    projectId: 'datingtp-25ee1',
    storageBucket: 'datingtp-25ee1.firebasestorage.app',
    iosBundleId: 'com.example.datingtp',
  );

  // macOS configuration
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBBhbkzOQz60EB31yaU4y8kENjH1k_9BRE',
    appId: '1:668063776884:ios:YOUR_MACOS_APP_ID',
    messagingSenderId: '668063776884',
    projectId: 'datingtp-25ee1',
    storageBucket: 'datingtp-25ee1.firebasestorage.app',
    iosBundleId: 'com.example.datingtp',
  );

  // Windows configuration
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBBhbkzOQz60EB31yaU4y8kENjH1k_9BRE',
    appId: '1:668063776884:web:13487ba66b78fa8ce1d121',
    messagingSenderId: '668063776884',
    projectId: 'datingtp-25ee1',
    authDomain: 'datingtp-25ee1.firebaseapp.com',
    storageBucket: 'datingtp-25ee1.firebasestorage.app',
    measurementId: 'G-TMEG9CY8X0',
  );

  // Linux configuration
  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'AIzaSyBBhbkzOQz60EB31yaU4y8kENjH1k_9BRE',
    appId: '1:668063776884:web:13487ba66b78fa8ce1d121',
    messagingSenderId: '668063776884',
    projectId: 'datingtp-25ee1',
    authDomain: 'datingtp-25ee1.firebaseapp.com',
    storageBucket: 'datingtp-25ee1.firebasestorage.app',
    measurementId: 'G-TMEG9CY8X0',
  );
}
