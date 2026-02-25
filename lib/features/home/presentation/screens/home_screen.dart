import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_32/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_application_32/features/auth/presentation/screens/auth_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({required this.authRepository, super.key});

  final AuthRepository authRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _displayNameController;
  late final TextEditingController _photoUrlController;
  bool _isSaving = false;
  String? _profileError;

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
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage:
                      user.photoUrl != null && user.photoUrl!.isNotEmpty
                      ? NetworkImage(user.photoUrl!)
                      : null,
                  child: user.photoUrl == null || user.photoUrl!.isEmpty
                      ? const Icon(Icons.person, size: 40)
                      : null,
                ),
                const SizedBox(height: 16),
                Text(
                  user.displayName?.isNotEmpty == true
                      ? user.displayName!
                      : 'Без имени',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(user.email ?? 'Email не указан'),
                const SizedBox(height: 20),
                TextField(
                  controller: _displayNameController,
                  decoration: const InputDecoration(
                    labelText: 'Отображаемое имя',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _photoUrlController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'URL фотографии',
                  ),
                ),
                const SizedBox(height: 12),
                if (_profileError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      _profileError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Сохранить профиль'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
