import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

Future<FirebaseApp>initializeFirebase()=>Firebase.initializeApp(
  options: kIsWeb ? const FirebaseOptions(
      apiKey: 'sk-or...',
      appId: '1:740020115756:web:08258746aca5c6dfcbf489',
      messagingSenderId: '740020115756',
      projectId: 'ai-student-assistant-c377e',
      authDomain: 'ai-student-assistant-c377e.firebaseapp.com',
      storageBucket: 'ai-student-assistant-c377e.firebasestorage.app',
  )
  :null,
);