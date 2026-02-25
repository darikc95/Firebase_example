import 'package:flutter/material.dart';
import 'package:flutter_application_32/app/auth_gate.dart';
import 'package:flutter_application_32/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_32/features/auth/presentation/screens/auth_screen.dart';
import 'package:flutter_application_32/features/home/presentation/screens/home_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({required this.authRepository, super.key});

  final AuthRepository authRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Homework #32',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      routes: {
        '/login': (_) => AuthScreen(authRepository: authRepository),
        '/home': (_) => HomeScreen(authRepository: authRepository),
      },
      home: AuthGate(authRepository: authRepository),
    );
  }
}
