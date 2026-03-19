import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_32/app/app.dart';
import 'package:flutter_application_32/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:flutter_application_32/features/notes/data/repositories/firestore_notes_repository.dart';
import 'package:flutter_application_32/features/notifications/notification_service.dart';
import "firebase_options.dart";

import 'package:flutter_application_32/features/notifications/notification_utils.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationService().init();
  final authRepository = FirebaseAuthRepository(FirebaseAuth.instance);
  final notesRepository = FirestoreNotesRepository(
    FirebaseFirestore.instance,
    FirebaseAuth.instance,
  );
  // Сохраняем и обновляем device token после авторизации
  FirebaseAuth.instance.authStateChanges().listen((user) {
    if (user != null) {
      saveDeviceTokenToFirestore(user.uid);
      listenTokenChanges(user.uid);
    } else {
      stopListeningTokenChanges();
    }
  });
  runApp(
    MyApp(authRepository: authRepository, notesRepository: notesRepository),
  );
}
