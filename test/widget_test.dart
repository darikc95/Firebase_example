import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_32/app/app.dart';
import 'package:flutter_application_32/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_32/features/auth/domain/repositories/auth_repository.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Stream<AppUser?> authStateChanges() => Stream.value(null);

  @override
  AppUser? get currentUser => null;

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {}

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<void> signUp({
    required String email,
    required String password,
    String? displayName,
    String? photoUrl,
  }) async {}

  @override
  Future<void> updateProfile({String? displayName, String? photoUrl}) async {}
}

void main() {
  testWidgets('Shows auth screen for guest user', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(authRepository: _FakeAuthRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Вход'), findsWidgets);
  });
}
