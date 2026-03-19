import 'package:flutter/material.dart';
import 'package:flutter_application_32/app/auth_gate.dart';
import 'package:flutter_application_32/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_32/features/auth/presentation/screens/auth_screen.dart';
import 'package:flutter_application_32/features/home/presentation/screens/home_screen.dart';
import 'package:flutter_application_32/features/notes/domain/repositories/notes_repository.dart';

import 'package:flutter_application_32/features/notifications/notification_service.dart';
import 'package:flutter_application_32/features/notifications/notification_details_screen.dart';
import 'package:flutter_application_32/features/notifications/notification_settings_screen.dart';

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
    // Инициализация NotificationService
    return MaterialApp(
      navigatorKey: NotificationService().navigatorKey,
      title: 'Homework #34',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      routes: {
        '/login': (_) => AuthScreen(authRepository: authRepository),
        '/home': (_) => HomeScreen(
          authRepository: authRepository,
          notesRepository: notesRepository,
        ),
        '/notification_details': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          return NotificationDetailsScreen(
            payload: args is Map<String, dynamic> ? args : null,
          );
        },
        '/notification_settings': (_) => const NotificationSettingsScreen(),
      },
      home: AuthGate(
        authRepository: authRepository,
        notesRepository: notesRepository,
      ),
    );
  }
}
