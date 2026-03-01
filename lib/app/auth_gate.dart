import 'package:flutter/material.dart';
import 'package:flutter_application_32/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_32/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_32/features/auth/presentation/screens/auth_screen.dart';
import 'package:flutter_application_32/features/home/presentation/screens/home_screen.dart';
import 'package:flutter_application_32/features/notes/domain/repositories/notes_repository.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({
    required this.authRepository,
    required this.notesRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final NotesRepository notesRepository;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: authRepository.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return HomeScreen(
            authRepository: authRepository,
            notesRepository: notesRepository,
          );
        }

        return AuthScreen(authRepository: authRepository);
      },
    );
  }
}
