import 'package:flutter/material.dart';
import 'package:flutter_application_32/app/auth_gate.dart';
import 'package:flutter_application_32/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_32/features/auth/presentation/screens/auth_screen.dart';
import 'package:flutter_application_32/features/home/presentation/screens/home_screen.dart';
import 'package:flutter_application_32/features/notes/domain/repositories/notes_repository.dart';

class MyApp extends StatelessWidget {
  const MyApp({
    required this.authRepository,
    required this.notesRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final NotesRepository notesRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homework #33',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      routes: {
        '/login': (_) => AuthScreen(authRepository: authRepository),
        '/home': (_) => HomeScreen(
          authRepository: authRepository,
          notesRepository: notesRepository,
        ),
      },
      home: AuthGate(
        authRepository: authRepository,
        notesRepository: notesRepository,
      ),
    );
  }
}
