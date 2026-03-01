import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_32/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_32/features/auth/presentation/screens/auth_screen.dart';
import 'package:flutter_application_32/features/notes/domain/entities/note_item.dart';
import 'package:flutter_application_32/features/notes/domain/repositories/notes_repository.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.authRepository,
    required this.notesRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final NotesRepository notesRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _statuses = ['todo', 'in_progress', 'done'];
  static const List<String> _categories = [
    'personal',
    'work',
    'study',
    'other',
  ];

  late final TextEditingController _displayNameController;
  late final TextEditingController _photoUrlController;
  final _noteTitleController = TextEditingController();
  final _noteDescriptionController = TextEditingController();
  final _noteTagsController = TextEditingController();
  final _searchController = TextEditingController();

  String _newNoteStatus = _statuses.first;
  String _newNoteCategory = _categories.first;
  String _statusFilter = 'all';
  String _categoryFilter = 'all';
  String _searchTerm = '';

  int _visibleCount = 10;
  bool _isSaving = false;
  bool _isSavingNote = false;
  String? _profileError;
  String? _noteError;

  @override
  void initState() {
    super.initState();
    final user = widget.authRepository.currentUser;
    _displayNameController = TextEditingController(
      text: user?.displayName ?? '',
    );
    _photoUrlController = TextEditingController(text: user?.photoUrl ?? '');
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _photoUrlController.dispose();
    _noteTitleController.dispose();
    _noteDescriptionController.dispose();
    _noteTagsController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    setState(() {
      _isSaving = true;
      _profileError = null;
    });

    try {
      await widget.authRepository.updateProfile(
        displayName: _displayNameController.text.trim(),
        photoUrl: _photoUrlController.text.trim(),
      );

      if (!mounted) {
        return;
      }
      setState(() {});
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Профиль сохранён')));
    } on FirebaseAuthException catch (error) {
      setState(() {
        _profileError = 'Ошибка сохранения: ${error.message ?? error.code}';
      });
    } catch (_) {
      setState(() {
        _profileError = 'Не удалось сохранить профиль.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  List<String> _parseTags(String rawTags) {
    return rawTags
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList(growable: false);
  }

  Future<void> _addNote() async {
    final title = _noteTitleController.text.trim();
    final description = _noteDescriptionController.text.trim();
    final tags = _parseTags(_noteTagsController.text);

    if (title.isEmpty) {
      setState(() {
        _noteError = 'Введите название заметки.';
      });
      return;
    }

    setState(() {
      _isSavingNote = true;
      _noteError = null;
    });

    try {
      await widget.notesRepository.addNote(
        title: title,
        description: description,
        status: _newNoteStatus,
        category: _newNoteCategory,
        tags: tags,
      );

      if (!mounted) {
        return;
      }

      _noteTitleController.clear();
      _noteDescriptionController.clear();
      _noteTagsController.clear();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Заметка добавлена')));
    } on FirebaseAuthException catch (error) {
      setState(() {
        _noteError = 'Ошибка доступа: ${error.message ?? error.code}';
      });
    } catch (_) {
      setState(() {
        _noteError = 'Не удалось добавить заметку.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSavingNote = false;
        });
      }
    }
  }

  Future<void> _deleteNote(String id) async {
    try {
      await widget.notesRepository.deleteNote(id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Заметка удалена')));
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось удалить заметку')),
      );
    }
  }

  Future<void> _editNote(NoteItem note) async {
    final titleController = TextEditingController(text: note.title);
    final descriptionController = TextEditingController(text: note.description);
    final tagsController = TextEditingController(text: note.tags.join(', '));
    String selectedStatus = note.status;
    String selectedCategory = note.category;
    String? dialogError;

    final result = await showDialog<NoteItem>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Редактировать заметку'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Название'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(labelText: 'Описание'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: tagsController,
                      decoration: const InputDecoration(
                        labelText: 'Теги через запятую',
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedStatus,
                      items: _statuses
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedStatus = value;
                          });
                        }
                      },
                      decoration: const InputDecoration(labelText: 'Статус'),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      items: _categories
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            selectedCategory = value;
                          });
                        }
                      },
                      decoration: const InputDecoration(labelText: 'Категория'),
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        dialogError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Отмена'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.trim().isEmpty) {
                      setDialogState(() {
                        dialogError = 'Название не может быть пустым.';
                      });
                      return;
                    }

                    Navigator.of(context).pop(
                      note.copyWith(
                        title: titleController.text.trim(),
                        description: descriptionController.text.trim(),
                        status: selectedStatus,
                        category: selectedCategory,
                        tags: _parseTags(tagsController.text),
                      ),
                    );
                  },
                  child: const Text('Сохранить'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
    tagsController.dispose();

    if (result == null) {
      return;
    }

    try {
      await widget.notesRepository.updateNote(result);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Заметка обновлена')));
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось обновить заметку')),
      );
    }
  }

  void _loadMore() {
    setState(() {
      _visibleCount += 10;
    });
  }

  Widget _buildNotesList() {
    return StreamBuilder<List<NoteItem>>(
      stream: widget.notesRepository.watchNotes(
        status: _statusFilter,
        category: _categoryFilter,
        searchTerm: _searchTerm,
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          final errorText = snapshot.error.toString();
          final isIndexError =
              errorText.contains('failed-precondition') ||
              errorText.contains('requires an index');
          return Center(
            child: Text(
              isIndexError
                  ? 'Для этого фильтра Firestore создаёт индекс. Подождите 1–2 минуты и обновите экран.'
                  : 'Ошибка загрузки: ${snapshot.error}',
              textAlign: TextAlign.center,
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final notes = snapshot.data ?? const <NoteItem>[];
        if (notes.isEmpty) {
          return const Center(
            child: Text('Заметок пока нет. Добавьте первую заметку.'),
          );
        }

        final visibleNotes = notes.take(_visibleCount).toList(growable: false);
        final hasMore = notes.length > visibleNotes.length;

        return ListView.builder(
          itemCount: visibleNotes.length + (hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == visibleNotes.length) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: OutlinedButton(
                  onPressed: _loadMore,
                  child: const Text('Загрузить ещё'),
                ),
              );
            }

            final note = visibleNotes[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                title: Text(note.title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (note.description.isNotEmpty) Text(note.description),
                    const SizedBox(height: 4),
                    Text(
                      'Статус: ${note.status} • Категория: ${note.category}',
                    ),
                    if (note.tags.isNotEmpty)
                      Text('Теги: ${note.tags.join(', ')}'),
                  ],
                ),
                isThreeLine: note.description.isNotEmpty,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _editNote(note),
                      icon: const Icon(Icons.edit),
                      tooltip: 'Редактировать',
                    ),
                    IconButton(
                      onPressed: () => _deleteNote(note.id),
                      icon: const Icon(Icons.delete),
                      tooltip: 'Удалить',
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.authRepository.currentUser;
    if (user == null) {
      return AuthScreen(authRepository: widget.authRepository);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Домашняя страница'),
        actions: [
          IconButton(
            onPressed: () async {
              await widget.authRepository.signOut();
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Выйти из аккаунта',
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundImage:
                                  user.photoUrl != null &&
                                      user.photoUrl!.isNotEmpty
                                  ? NetworkImage(user.photoUrl!)
                                  : null,
                              child:
                                  user.photoUrl == null ||
                                      user.photoUrl!.isEmpty
                                  ? const Icon(Icons.person)
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.displayName?.isNotEmpty == true
                                        ? user.displayName!
                                        : 'Без имени',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  Text(user.email ?? 'Email не указан'),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _displayNameController,
                          decoration: const InputDecoration(
                            labelText: 'Отображаемое имя',
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _photoUrlController,
                          keyboardType: TextInputType.url,
                          decoration: const InputDecoration(
                            labelText: 'URL фотографии',
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_profileError != null)
                          Text(
                            _profileError!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _saveProfile,
                            child: _isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Сохранить профиль'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Новая заметка',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _noteTitleController,
                          decoration: const InputDecoration(
                            labelText: 'Название',
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _noteDescriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Описание',
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _noteTagsController,
                          decoration: const InputDecoration(
                            labelText: 'Теги через запятую',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _newNoteStatus,
                                decoration: const InputDecoration(
                                  labelText: 'Статус',
                                ),
                                items: _statuses
                                    .map(
                                      (value) => DropdownMenuItem(
                                        value: value,
                                        child: Text(value),
                                      ),
                                    )
                                    .toList(growable: false),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      _newNoteStatus = value;
                                    });
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _newNoteCategory,
                                decoration: const InputDecoration(
                                  labelText: 'Категория',
                                ),
                                items: _categories
                                    .map(
                                      (value) => DropdownMenuItem(
                                        value: value,
                                        child: Text(value),
                                      ),
                                    )
                                    .toList(growable: false),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      _newNoteCategory = value;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (_noteError != null)
                          Text(
                            _noteError!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: _isSavingNote ? null : _addNote,
                            child: _isSavingNote
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Добавить'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          labelText: 'Поиск (title/tags/category)',
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _searchTerm = _searchController.text.trim();
                                _visibleCount = 10;
                              });
                            },
                            icon: const Icon(Icons.search),
                          ),
                        ),
                        onSubmitted: (value) {
                          setState(() {
                            _searchTerm = value.trim();
                            _visibleCount = 10;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _statusFilter,
                        decoration: const InputDecoration(
                          labelText: 'Фильтр статус',
                        ),
                        items: ['all', ..._statuses]
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _statusFilter = value;
                              _visibleCount = 10;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _categoryFilter,
                        decoration: const InputDecoration(
                          labelText: 'Фильтр категория',
                        ),
                        items: ['all', ..._categories]
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _categoryFilter = value;
                              _visibleCount = 10;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(child: _buildNotesList()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
