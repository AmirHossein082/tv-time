import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/providers.dart';

/// آیا کاربر وارد نشده (مهمان) است؟
final isGuestProvider = Provider<bool>((ref) {
  final auth = ref.watch(authStateProvider);
  return auth.asData?.value == null;
});

final isMemberProvider = Provider<bool>((ref) => !ref.watch(isGuestProvider));

/// بنر بالای صفحات عمومی برای کاربر مهمان
class GuestModeBanner extends ConsumerWidget {
  const GuestModeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuest = ref.watch(isGuestProvider);
    if (!isGuest) return const SizedBox.shrink();

    return Material(
      color: const Color(0xFF2A2A2A),
      child: InkWell(
        onTap: () => context.push('/auth/login'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.person_outline, size: 20, color: Colors.amber),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'در حال مشاهده به‌عنوان مهمان — برای ثبت وضعیت، امتیاز و فهرست وارد شوید',
                  style: TextStyle(fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: () => context.push('/auth/login'),
                child: const Text('ورود'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// کارت دعوت به ورود برای قابلیت‌های مخصوص عضو
class MemberOnlyCard extends StatelessWidget {
  const MemberOnlyCard({
    super.key,
    this.title = 'این بخش مخصوص اعضای ثبت‌نام‌شده است',
    this.description =
        'برای ثبت وضعیت تماشا، امتیاز، نظر، فهرست تماشا و آمار فعالیت باید وارد شوید.',
    this.redirectPath,
  });

  final String title;
  final String description;
  final String? redirectPath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.lock_outline, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(description, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final redirect = redirectPath ??
                    GoRouterState.of(context).uri.toString();
                context.push(
                  '/auth/login?redirect=${Uri.encodeComponent(redirect)}',
                );
              },
              child: const Text('ورود به حساب'),
            ),
            TextButton(
              onPressed: () => context.push('/auth/register'),
              child: const Text('ثبت‌نام رایگان'),
            ),
          ],
        ),
      ),
    );
  }
}

/// صفحه کامل برای وقتی مهمان به بخش عضو می‌رود
class GuestGatePage extends StatelessWidget {
  const GuestGatePage({
    super.key,
    required this.title,
    required this.allowedHint,
    required this.memberHint,
  });

  final String title;
  final String allowedHint;
  final String memberHint;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.person_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'شما کاربر مهمان هستید',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          _PermissionTile(
            icon: Icons.check_circle_outline,
            color: Colors.green,
            title: 'به‌عنوان مهمان می‌توانید',
            body: allowedHint,
          ),
          const SizedBox(height: 12),
          _PermissionTile(
            icon: Icons.lock_outline,
            color: Colors.orange,
            title: 'بعد از ورود می‌توانید',
            body: memberHint,
          ),
          const SizedBox(height: 24),
          MemberOnlyCard(
            title: 'ورود برای استفاده از این بخش',
            description: memberHint,
          ),
        ],
      ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        subtitle: Text(body),
      ),
    );
  }
}

Future<bool> ensureMember(BuildContext context, WidgetRef ref) async {
  final isGuest = ref.read(isGuestProvider);
  if (!isGuest) return true;

  final goLogin = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('ورود لازم است'),
      content: const Text(
        'این عملیات مخصوص کاربران عضو است.\n'
        'کاربر مهمان فقط می‌تواند جستجو کند و جزئیات فیلم/سریال را ببیند.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('ادامه به‌عنوان مهمان'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('ورود'),
        ),
      ],
    ),
  );

  if (goLogin == true && context.mounted) {
    final redirect = GoRouterState.of(context).uri.toString();
    await context.push(
      '/auth/login?redirect=${Uri.encodeComponent(redirect)}',
    );
  }
  return false;
}
