import 'package:flutter_application_32/features/notes/domain/entities/note_item.dart';

abstract class NotesRepository {
  Stream<List<NoteItem>> watchNotes({
    String? status,
    String? category,
    String? searchTerm,
  });

  Future<void> addNote({
    required String title,
    required String description,
    required String status,
    required String category,
    required List<String> tags,
  });

  Future<void> updateNote(NoteItem note);

  Future<void> deleteNote(String id);
}
