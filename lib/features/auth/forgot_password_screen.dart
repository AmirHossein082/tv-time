import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/persian_digits.dart';
import '../../core/utils/validators.dart';
import '../../providers/providers.dart';

enum _ResetStep { email, code, password }

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  _ResetStep _step = _ResetStep.email;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final repo = ref.read(authRepositoryProvider);
      switch (_step) {
        case _ResetStep.email:
          final otp = await repo.requestPasswordResetCode(
            _emailController.text,
          );
          if (!mounted) return;
          setState(() => _step = _ResetStep.code);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'کد تأیید ارسال شد. کد آزمایشی نسخه محلی: ${otp.code.fa}',
              ),
              duration: const Duration(seconds: 10),
              behavior: SnackBarBehavior.floating,
            ),
          );
        case _ResetStep.code:
          await repo.verifyPasswordResetCode(
            email: _emailController.text,
            code: _codeController.text.en,
          );
          if (!mounted) return;
          setState(() => _step = _ResetStep.password);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('هویت شما تأیید شد.')),
          );
        case _ResetStep.password:
          await repo.resetPassword(
            _emailController.text,
            _passwordController.text,
          );
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('رمز عبور با موفقیت تغییر کرد.')),
          );
          context.go('/auth/login');
      }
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
    return Scaffold(
      appBar: AppBar(title: const Text('بازیابی رمز عبور')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                switch (_step) {
                  _ResetStep.email => '۱. دریافت کد تأیید',
                  _ResetStep.code => '۲. تأیید کد',
                  _ResetStep.password => '۳. تعیین رمز عبور جدید',
                },
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'کد شش‌رقمی ده دقیقه اعتبار دارد. در نسخه محلی پروژه، '
                'کد برای آزمایش در پیام بالای صفحه نمایش داده می‌شود.',
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _emailController,
                enabled: _step == _ResetStep.email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'ایمیل'),
                validator: Validators.email,
              ),
              if (_step == _ResetStep.code) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _codeController,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(labelText: 'کد تأیید'),
                  validator: (value) {
                    if (value == null ||
                        !RegExp(r'^\d{6}$').hasMatch(value.trim().en)) {
                      return 'کد شش‌رقمی را وارد کنید.';
                    }
                    return null;
                  },
                ),
              ],
              if (_step == _ResetStep.password) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  autofocus: true,
                  obscureText: true,
                  decoration:
                      const InputDecoration(labelText: 'رمز عبور جدید'),
                  validator: Validators.password,
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const CircularProgressIndicator(strokeWidth: 2)
                    : Text(
                        switch (_step) {
                          _ResetStep.email => 'ارسال کد',
                          _ResetStep.code => 'تأیید کد',
                          _ResetStep.password => 'تغییر رمز عبور',
                        },
                      ),
              ),
              if (_step == _ResetStep.code)
                TextButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          _codeController.clear();
                          setState(() => _step = _ResetStep.email);
                        },
                  child: const Text('ارسال دوباره کد'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
