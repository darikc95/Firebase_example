import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_32/app/app.dart';
import 'package:flutter_application_32/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:flutter_application_32/features/notes/data/repositories/firestore_notes_repository.dart';
import "firebase_options.dart";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final authRepository = FirebaseAuthRepository(FirebaseAuth.instance);
  final notesRepository = FirestoreNotesRepository(
    FirebaseFirestore.instance,
    FirebaseAuth.instance,
  );
  runApp(
    MyApp(authRepository: authRepository, notesRepository: notesRepository),
  );
}
