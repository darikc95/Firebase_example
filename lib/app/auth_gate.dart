import 'package:flutter/material.dart';
import 'package:flutter_application_32/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_32/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_32/features/auth/presentation/screens/auth_screen.dart';
import 'package:flutter_application_32/features/home/presentation/screens/home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({required this.authRepository, super.key});

  final AuthRepository authRepository;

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
          return HomeScreen(authRepository: authRepository);
        }

        return AuthScreen(authRepository: authRepository);
      },
    );
  }
}
