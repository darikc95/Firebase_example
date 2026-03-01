import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_32/app/app.dart';
import 'package:flutter_application_32/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_32/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_32/features/notes/domain/entities/note_item.dart';
import 'package:flutter_application_32/features/notes/domain/repositories/notes_repository.dart';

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

class _FakeNotesRepository implements NotesRepository {
  @override
  Future<void> addNote({
    required String title,
    required String description,
    required String status,
    required String category,
    required List<String> tags,
  }) async {}

  @override
  Future<void> deleteNote(String id) async {}

  @override
  Future<void> updateNote(NoteItem note) async {}

  @override
  Stream<List<NoteItem>> watchNotes({
    String? status,
    String? category,
    String? searchTerm,
  }) => Stream.value(const <NoteItem>[]);
}

void main() {
  testWidgets('Shows auth screen for guest user', (WidgetTester tester) async {
    await tester.pumpWidget(
      MyApp(
        authRepository: _FakeAuthRepository(),
        notesRepository: _FakeNotesRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Вход'), findsWidgets);
  });
}
