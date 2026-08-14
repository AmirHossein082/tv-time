import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';

import '../../core/utils/validators.dart';
import '../../features/auth/welcome_screen.dart';
import '../../providers/providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.redirect});

  final String? redirect;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _localAuth = LocalAuthentication();
  bool _rememberMe = true;
  bool _enableBiometric = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(authStateProvider.notifier).login(
            email: _emailController.text,
            password: _passwordController.text,
            rememberMe: _rememberMe,
          );
      if (_enableBiometric) {
        await ref.read(authRepositoryProvider).setBiometricEnabled(true);
      }
      await setGuestSession(ref, false);
      if (!mounted) return;
      context.go(widget.redirect ?? '/home');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ایمیل یا رمز عبور اشتباه است.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _tryBiometricUnlock() async {
    final repo = ref.read(authRepositoryProvider);
    if (!repo.isBiometricEnabled()) return;

    try {
      final canCheck = await _localAuth.canCheckBiometrics ||
          await _localAuth.isDeviceSupported();
      if (!canCheck) return;

      final ok = await _localAuth.authenticate(
        localizedReason: 'برای ورود بیومتریک تأیید کنید',
        options: const AuthenticationOptions(biometricOnly: true),
      );
      if (!ok) return;

      final user = await repo.getCurrentUser();
      if (user == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('نشست ذخیره‌شده یافت نشد. با ایمیل وارد شوید.'),
          ),
        );
        return;
      }

      await setGuestSession(ref, false);
      await ref.read(authStateProvider.notifier).restoreSessionAfterBiometric();
      if (!mounted) return;
      context.go(widget.redirect ?? '/home');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ورود بیومتریک در دسترس نیست. با ایمیل وارد شوید.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryBiometricUnlock();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ورود')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'ورود با ایمیل و رمز عبور',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'ایمیل'),
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'رمز عبور'),
                validator: Validators.password,
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _rememberMe,
                onChanged: _enableBiometric
                    ? null
                    : (value) =>
                        setState(() => _rememberMe = value ?? true),
                title: const Text('مرا به خاطر بسپار (تا ۱ ماه)'),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _enableBiometric,
                onChanged: (value) => setState(() {
                  _enableBiometric = value ?? false;
                  if (_enableBiometric) _rememberMe = true;
                }),
                title: const Text('فعال‌سازی ورود بیومتریک برای دفعات بعد'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('ورود'),
              ),
              TextButton(
                onPressed: () => context.push('/auth/forgot-password'),
                child: const Text('فراموشی رمز عبور'),
              ),
              TextButton(
                onPressed: () => context.push('/auth/register'),
                child: const Text('ثبت‌نام'),
              ),
              TextButton(
                onPressed: () async {
                  await setGuestSession(ref, true);
                  if (context.mounted) context.go('/home');
                },
                child: const Text('ادامه به‌عنوان مهمان'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
