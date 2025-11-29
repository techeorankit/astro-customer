import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    // ignore: missing_enum_constant_in_switch
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
    // case TargetPlatform.windows:
    //   return web;
      default:
        return android;
    }
  }
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyAKBIQ7zgDy-m9ehrVaYVvWPG2V2hR-Mzc",
    authDomain: "astroway-diploy.firebaseapp.com",
    projectId: "taugapp-ec80a",
    storageBucket: "taugapp-ec80a.firebasestorage.app",
    messagingSenderId: "473954053393", //381086206621
    appId: "1:473954053393:android:2d8c3b3f2de2c7e53270b0",
    measurementId: "G-KBPRBBZRYC",
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzaSyAKBIQ7zgDy-m9ehrVaYVvWPG2V2hR-Mzc",
    appId: "1:473954053393:android:2d8c3b3f2de2c7e53270b0",
    messagingSenderId: "473954053393",
    projectId: "taugapp-ec80a",
    storageBucket: "taugapp-ec80a.firebasestorage.app",
    iosBundleId: 'com.astrowaydiploy.user',
    measurementId: "G-KBPRBBZRYC",
  );

  static const FirebaseOptions web = FirebaseOptions(
      apiKey: "AIzaSyAyiZi-oi6QilI2X-7hNcCgtbmRT2WLAhs",
      authDomain: "astroway-diploy.firebaseapp.com",
      databaseURL: "https://astroway-diploy-default-rtdb.firebaseio.com",
      projectId: "taugapp-ec80a",
      storageBucket: "taugapp-ec80a.firebasestorage.app",
      messagingSenderId: "473954053393",
      appId: "1:473954053393:android:2d8c3b3f2de2c7e53270b0",
      measurementId: "G-XY1LD81J6X");
}
