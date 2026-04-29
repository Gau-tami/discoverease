import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.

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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBPFfwJa8VGU_4DjowBIoz1Sb8kcrR5nuw',
    appId: '1:890389630592:web:221fcf6c2827851e40e065',
    messagingSenderId: '890389630592',
    projectId: 'discover1-b8242',
    authDomain: 'discover1-b8242.firebaseapp.com',
    storageBucket: 'discover1-b8242.firebasestorage.app',
    measurementId: 'G-WRFZE4G9BF',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBvLOdcv4HhSA1hRrsRd1rUwRQafZluXMQ',
    appId: '1:890389630592:android:406db656205cddb540e065',
    messagingSenderId: '890389630592',
    projectId: 'discover1-b8242',
    storageBucket: 'discover1-b8242.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAOCBar7oPGj_hy7xKhpZt7XTdnIGR-Pv8',
    appId: '1:890389630592:ios:ab4b524d6517207a40e065',
    messagingSenderId: '890389630592',
    projectId: 'discover1-b8242',
    storageBucket: 'discover1-b8242.firebasestorage.app',
    iosBundleId: 'com.example.travelPlannerApp',
  );
}
