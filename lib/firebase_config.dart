import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

Future<FirebaseApp> initializeFirebase() => Firebase.initializeApp(
  options: kIsWeb
      ? const FirebaseOptions(
    apiKey: 'AIzaSyDzxQ5TJQ-MDsh-eaBWfGd_7zOInlWyyzs',
    appId: '1:1003568030465:web:0a962f1c6e29e8649cf100',
    messagingSenderId: '1003568030465',
    projectId: 'ai-student-assistant-bcd34',
    authDomain: 'ai-student-assistant-bcd34.firebaseapp.com',
    storageBucket: 'ai-student-assistant-bcd34.firebasestorage.app',
  )
      : null,
);