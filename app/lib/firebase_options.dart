import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Configurações do Firebase para as plataformas suportadas.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Firebase não configurado para esta plataforma.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAQNBygmcKsvwSrIs10wr6BX0Pu1Eyq3F4',
    appId: '1:991096446448:android:9f3101d22a0f874f1c9135',
    messagingSenderId: '991096446448',
    projectId: 'queimadazero-f3992',
    storageBucket: 'queimadazero-f3992.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCekqKnGezvH7fen8xe7kU5g58u9P5y150',
    appId: '1:991096446448:web:39447ae13732699c1c9135',
    messagingSenderId: '991096446448',
    projectId: 'queimadazero-f3992',
    authDomain: 'queimadazero-f3992.firebaseapp.com',
    storageBucket: 'queimadazero-f3992.firebasestorage.app',
  );
}
