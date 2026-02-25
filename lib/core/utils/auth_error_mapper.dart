import 'package:firebase_auth/firebase_auth.dart';

String mapFirebaseAuthError(FirebaseAuthException error) {
  switch (error.code) {
    case 'invalid-email':
      return 'Некорректный email.';
    case 'user-not-found':
      return 'Пользователь не найден.';
    case 'wrong-password':
    case 'invalid-credential':
      return 'Неверный email или пароль.';
    case 'email-already-in-use':
      return 'Этот email уже используется.';
    case 'weak-password':
      return 'Ненадежный пароль (минимум 6 символов).';
    case 'too-many-requests':
      return 'Слишком много попыток. Попробуйте позже.';
    default:
      return 'Ошибка авторизации: ${error.message ?? error.code}';
  }
}
