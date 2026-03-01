import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_32/features/notes/domain/entities/note_item.dart';
import 'package:flutter_application_32/features/notes/domain/repositories/notes_repository.dart';

class FirestoreNotesRepository implements NotesRepository {
  FirestoreNotesRepository(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _notesCollection =>
      _firestore.collection('notes');

  String get _currentUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Пользователь не авторизован');
    }
    return uid;
  }

  @override
  Stream<List<NoteItem>> watchNotes({
    String? status,
    String? category,
    String? searchTerm,
  }) {
    Query<Map<String, dynamic>> query = _notesCollection
        .where('uid', isEqualTo: _currentUid)
        .orderBy('updatedAt', descending: true);

    if (status != null && status != 'all') {
      query = query.where('status', isEqualTo: status);
    }

    if (category != null && category != 'all') {
      query = query.where('category', isEqualTo: category);
    }

    final normalizedSearch = (searchTerm ?? '').trim().toLowerCase();
    if (normalizedSearch.isNotEmpty) {
      query = query.where('searchTokens', arrayContains: normalizedSearch);
    }

    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => _mapDocToNote(doc))
          .toList(growable: false),
    );
  }

  @override
  Future<void> addNote({
    required String title,
    required String description,
    required String status,
    required String category,
    required List<String> tags,
  }) {
    final normalizedTags = _normalizeTags(tags);
    final searchTokens = _buildSearchTokens(
      title: title,
      description: description,
      category: category,
      tags: normalizedTags,
    );

    return _notesCollection.add({
      'uid': _currentUid,
      'title': title.trim(),
      'description': description.trim(),
      'status': status,
      'category': category,
      'tags': normalizedTags,
      'searchTokens': searchTokens,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateNote(NoteItem note) {
    final normalizedTags = _normalizeTags(note.tags);
    final searchTokens = _buildSearchTokens(
      title: note.title,
      description: note.description,
      category: note.category,
      tags: normalizedTags,
    );

    return _notesCollection.doc(note.id).update({
      'title': note.title.trim(),
      'description': note.description.trim(),
      'status': note.status,
      'category': note.category,
      'tags': normalizedTags,
      'searchTokens': searchTokens,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteNote(String id) {
    return _notesCollection.doc(id).delete();
  }

  NoteItem _mapDocToNote(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();

    DateTime parseDate(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      }
      return DateTime.now();
    }

    final rawTags = data['tags'];
    final tags = rawTags is List
        ? rawTags.map((e) => e.toString()).toList(growable: false)
        : const <String>[];

    return NoteItem(
      id: doc.id,
      uid: data['uid']?.toString() ?? '',
      title: data['title']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      status: data['status']?.toString() ?? 'todo',
      category: data['category']?.toString() ?? 'personal',
      tags: tags,
      createdAt: parseDate(data['createdAt']),
      updatedAt: parseDate(data['updatedAt']),
    );
  }

  List<String> _normalizeTags(List<String> tags) {
    return tags
        .map((tag) => tag.trim().toLowerCase())
        .where((tag) => tag.isNotEmpty)
        .toSet()
        .toList(growable: false);
  }

  List<String> _buildSearchTokens({
    required String title,
    required String description,
    required String category,
    required List<String> tags,
  }) {
    final titleTokens = title
        .toLowerCase()
        .split(RegExp(r'\\s+'))
        .where((part) => part.isNotEmpty);
    final descriptionTokens = description
        .toLowerCase()
        .split(RegExp(r'\\s+'))
        .where((part) => part.isNotEmpty)
        .take(10);

    return {
      title.toLowerCase().trim(),
      category.toLowerCase().trim(),
      ...tags,
      ...titleTokens,
      ...descriptionTokens,
    }.where((token) => token.isNotEmpty).toList(growable: false);
  }
}
