import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/providers.dart';

/// اگر کاربر «ادامه به‌عنوان مهمان» را زده باشد
final guestSessionProvider = StateProvider<bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getBool('guest_session_active') ?? false;
});

Future<void> setGuestSession(WidgetRef ref, bool active) async {
  final prefs = ref.read(sharedPreferencesProvider);
  await prefs.setBool('guest_session_active', active);
  ref.read(guestSessionProvider.notifier).state = active;
}

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(
                Icons.movie_filter_outlined,
                size: 88,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'TV Time',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'مدیریت و دنبال کردن فیلم و سریال',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey,
                    ),
              ),
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'کاربر مهمان',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'جستجو، مشاهده جزئیات آثار محبوب، فصل‌ها و قسمت‌ها بدون ثبت‌نام.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'کاربر عضو',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'ثبت وضعیت تماشا، امتیاز، نظر، فهرست شخصی و آمار فعالیت.',
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () async {
                  await setGuestSession(ref, true);
                  if (context.mounted) context.go('/home');
                },
                child: const Text('ورود به‌عنوان مهمان'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.push('/auth/login'),
                child: const Text('ورود با ایمیل و رمز عبور'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.push('/auth/register'),
                child: const Text('ثبت‌نام'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// برای استفاده در init بدون WidgetRef
Future<void> persistGuestSession(SharedPreferences prefs, bool active) async {
  await prefs.setBool('guest_session_active', active);
}
