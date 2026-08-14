import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/validators.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/avatar_circle.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _bioController;
  String? _avatarPath;
  bool _isLoading = false;
  bool _picking = false;
  bool _initialized = false;

  void _initControllers() {
    if (_initialized) return;
    final user = ref.read(authStateProvider).valueOrNull;
    _firstNameController = TextEditingController(text: user?.firstName ?? '');
    _lastNameController = TextEditingController(text: user?.lastName ?? '');
    _usernameController = TextEditingController(text: user?.username ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
    _avatarPath = user?.avatarPath;
    _initialized = true;
  }

  @override
  void dispose() {
    if (_initialized) {
      _firstNameController.dispose();
      _lastNameController.dispose();
      _usernameController.dispose();
      _emailController.dispose();
      _bioController.dispose();
    }
    super.dispose();
  }

  Future<void> _changeAvatar() async {
    if (_picking) return;
    final source = await AvatarPicker.showSourceSheet(context);
    if (source == null || !mounted) return;

    setState(() => _picking = true);
    try {
      final user = ref.read(authStateProvider).valueOrNull;
      final path = await AvatarPicker.pickAndPersist(
        source: source,
        userId: user?.id,
      );
      if (path != null && mounted) {
        setState(() => _avatarPath = path);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('انتخاب تصویر ناموفق بود: $error')),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      final updated = user.copyWith(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        username: _usernameController.text.trim().toLowerCase(),
        email: _emailController.text.trim().toLowerCase(),
        bio: _bioController.text.trim(),
        avatarPath: _avatarPath,
        clearAvatar: _avatarPath == null,
      );
      await ref.read(authStateProvider.notifier).updateProfile(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('پروفایل ذخیره شد.')),
      );
      context.pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    _initControllers();
    final user = ref.watch(authStateProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('ویرایش پروفایل')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              AvatarCircle(
                path: _avatarPath,
                radius: 52,
                fallbackLetter: user?.firstName,
                showEditBadge: true,
                onTap: _picking ? null : _changeAvatar,
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _picking ? null : _changeAvatar,
                icon: _picking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.photo_camera_outlined),
                label: Text(
                  _avatarPath == null ? 'افزودن تصویر پروفایل' : 'تغییر تصویر پروفایل',
                ),
              ),
              if (_avatarPath != null)
                TextButton(
                  onPressed: () => setState(() => _avatarPath = null),
                  child: const Text('حذف تصویر'),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(labelText: 'نام'),
                validator: (v) => Validators.requiredField(v, 'نام'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(labelText: 'نام خانوادگی'),
                validator: (v) => Validators.requiredField(v, 'نام خانوادگی'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'نام کاربری'),
                validator: (v) => Validators.requiredField(v, 'نام کاربری'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'ایمیل'),
                validator: Validators.email,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bioController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'بیوگرافی'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _save,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('ذخیره'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
