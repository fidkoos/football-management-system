
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    return android;
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDBqGxykj2IjTfbUPOmiAW0knJvixCL13c',
    appId: '1:16735256973:web:7772fa6cab67462f0bbdc4',
    messagingSenderId: '16735256973',
    projectId: 'fir-fidkoos',
    authDomain: 'fir-fidkoos.firebaseapp.com',
    storageBucket: 'fir-fidkoos.firebasestorage.app',
    measurementId: 'G-2ZB8VSQV1J',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCHRNrYTWuEmrHenRhYGXjzOsZGKlp1-X8',
    appId: '1:16735256973:android:860ef736528171570bbdc4',
    messagingSenderId: '16735256973',
    projectId: 'fir-fidkoos',
    storageBucket: 'fir-fidkoos.firebasestorage.app',
  );
}
