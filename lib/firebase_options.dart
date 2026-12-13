// Valores del proyecto Firebase "A8SoporteQR". Son identificadores del cliente,
// no secretos: el acceso a los datos lo controlan las reglas de Firestore.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Plataforma no configurada.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDOrd9GR83_04K-EuIX5av4AR43v4H5HYo',
    appId: '1:918060432780:web:9a207306d23db8d554eaa9',
    messagingSenderId: '918060432780',
    projectId: 'a8soporteqr',
    authDomain: 'a8soporteqr.firebaseapp.com',
    storageBucket: 'a8soporteqr.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDIgk_-t_33-Wmv7c5zuZZqczGhrTeIJMs',
    appId: '1:918060432780:android:b3e6106581ef168254eaa9',
    messagingSenderId: '918060432780',
    projectId: 'a8soporteqr',
    storageBucket: 'a8soporteqr.firebasestorage.app',
  );
}
