// File generated from the fundedx Firebase project settings.
// ignore_for_file: type=lint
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBLuRcYiDC16k1HgY60ivcg1Pt1oDBHJ24',
    appId: '1:802303706938:web:cc4334b3d7482cd1eff203',
    messagingSenderId: '802303706938',
    projectId: 'fundedxindia-5d93e',
    authDomain: 'fundedxindia-5d93e.firebaseapp.com',
    storageBucket: 'fundedxindia-5d93e.firebasestorage.app',
    measurementId: 'G-HX09WTX8N5',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAr8m4kON1iCtu0cAWgrraggTK0Nq0UYyY',
    appId: '1:802303706938:android:f9e759f9f4f952dceff203',
    messagingSenderId: '802303706938',
    projectId: 'fundedxindia-5d93e',
    storageBucket: 'fundedxindia-5d93e.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCz78zT7_nb4kt5yGRuZ2Aw687g5CzvQ40',
    appId: '1:802303706938:ios:e52a546301391ab5eff203',
    messagingSenderId: '802303706938',
    projectId: 'fundedxindia-5d93e',
    storageBucket: 'fundedxindia-5d93e.firebasestorage.app',
    iosBundleId: 'com.example.fundedxapp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCz78zT7_nb4kt5yGRuZ2Aw687g5CzvQ40',
    appId: '1:802303706938:ios:e52a546301391ab5eff203',
    messagingSenderId: '802303706938',
    projectId: 'fundedxindia-5d93e',
    storageBucket: 'fundedxindia-5d93e.firebasestorage.app',
    iosBundleId: 'com.example.fundedxapp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBLuRcYiDC16k1HgY60ivcg1Pt1oDBHJ24',
    appId: '1:802303706938:web:6834fece92d9d244eff203',
    messagingSenderId: '802303706938',
    projectId: 'fundedxindia-5d93e',
    authDomain: 'fundedxindia-5d93e.firebaseapp.com',
    storageBucket: 'fundedxindia-5d93e.firebasestorage.app',
    measurementId: 'G-35L9EL7YXG',
  );
}
