import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_32/app/app.dart';
import 'package:flutter_application_32/features/auth/data/repositories/firebase_auth_repository.dart';
import "firebase_options.dart";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final authRepository = FirebaseAuthRepository(FirebaseAuth.instance);
  runApp(MyApp(authRepository: authRepository));
}
