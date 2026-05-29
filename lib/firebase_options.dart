import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform, kIsWeb;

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
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDXhFNUGVflmdgMZNFS8zpOVd9s8FG1omc',
    appId: '1:677114577718:web:cf50500be60b4f20556997',
    messagingSenderId: '677114577718',
    projectId: 'lave-20abf',
    authDomain: 'lave-20abf.firebaseapp.com',
    storageBucket: 'lave-20abf.firebasestorage.app',
    measurementId: 'G-44LHJELPPD',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDt4kgE5aU1NDu7kVRb2kU3n9l9WFtrnoU',
    appId: '1:677114577718:android:b9f01c2b882d4ae4556997',
    messagingSenderId: '677114577718',
    projectId: 'lave-20abf',
    storageBucket: 'lave-20abf.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDngxKeofOESSZayb-K5NzTvpKL7akz4QM',
    appId: '1:677114577718:ios:375d4711f649cf5e556997',
    messagingSenderId: '677114577718',
    projectId: 'lave-20abf',
    storageBucket: 'lave-20abf.firebasestorage.app',
    iosBundleId: 'com.example.stitchApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDngxKeofOESSZayb-K5NzTvpKL7akz4QM',
    appId: '1:677114577718:ios:375d4711f649cf5e556997',
    messagingSenderId: '677114577718',
    projectId: 'lave-20abf',
    storageBucket: 'lave-20abf.firebasestorage.app',
    iosBundleId: 'com.example.stitchApp',
  );
}
