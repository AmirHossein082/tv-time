import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/persian_digits.dart';
import '../../data/models/media_type.dart';
import '../../data/models/watch_status.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/avatar_circle.dart';
import '../auth/welcome_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final userDataRepo = ref.watch(userDataRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('پروفایل')),
      body: authState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (user) {
          if (user == null) {
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Icon(Icons.person_outline, size: 72, color: Colors.grey),
                const SizedBox(height: 12),
                Text(
                  'کاربر مهمان',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const Text(
                  'بدون ثبت‌نام می‌توانید آثار را جستجو و جزئیات را ببینید.\n'
                  'برای ثبت فعالیت شخصی باید عضو شوید.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                const _RoleCard(
                  title: 'دسترسی مهمان',
                  items: [
                    'جستجوی فیلم و سریال',
                    'مشاهده جزئیات آثار',
                    'مشاهده آثار محبوب و جدید',
                    'مشاهده فصل‌ها و قسمت‌های سریال',
                    'خواندن نظرات دیگران',
                  ],
                ),
                const SizedBox(height: 12),
                const _RoleCard(
                  title: 'دسترسی عضو',
                  items: [
                    'پروفایل شخصی',
                    'ثبت وضعیت تماشا',
                    'علامت‌گذاری قسمت‌های دیده‌شده',
                    'امتیاز و نظر',
                    'فهرست تماشا و فهرست‌های شخصی',
                    'آمار فعالیت',
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 40,
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                      textStyle: const TextStyle(fontSize: 13),
                    ),
                    onPressed: () => context.push('/auth/login'),
                    child: const Text('ورود'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      textStyle: const TextStyle(fontSize: 13),
                    ),
                    onPressed: () => context.push('/auth/register'),
                    child: const Text('ثبت‌نام'),
                  ),
                ),
              ],
            );
          }

          final statuses = userDataRepo.getAllWatchStatuses(user.id);
          final watchedMovies = statuses
              .where(
                (s) =>
                    s.mediaType == MediaType.movie &&
                    s.status == WatchStatus.watched,
              )
              .length;
          final followedSeries = statuses
              .where(
                (s) =>
                    s.mediaType == MediaType.series &&
                    (s.status == WatchStatus.watching ||
                        s.status == WatchStatus.watched ||
                        s.status == WatchStatus.interested),
              )
              .length;
          final interests = userDataRepo.getWatchlistItems(
            userId: user.id,
            category: WatchlistCategory.interested,
          );

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: AvatarCircle(
                  path: user.avatarPath,
                  radius: 48,
                  fallbackLetter: user.firstName,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                user.fullName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text('@${user.username}', textAlign: TextAlign.center),
              const SizedBox(height: 4),
              const Center(
                child: Chip(
                  avatar: Icon(Icons.verified_user, size: 16),
                  label: Text('کاربر عضو'),
                ),
              ),
              if (user.bio != null && user.bio!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(user.bio!, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 24),
              _InfoTile(label: 'ایمیل', value: user.email),
              _InfoTile(
                label: 'فیلم‌های تماشا شده',
                value: watchedMovies.fa,
              ),
              _InfoTile(
                label: 'سریال‌های دنبال‌شده',
                value: followedSeries.fa,
              ),
              _InfoTile(
                label: 'آثار مورد علاقه',
                value: interests.length.fa,
              ),
              const SizedBox(height: 16),
              _ProfileActionButton(
                icon: Icons.edit_outlined,
                label: 'ویرایش پروفایل',
                onPressed: () => context.push('/profile/edit'),
              ),
              _ProfileActionButton(
                icon: Icons.bar_chart_outlined,
                label: 'آمار فعالیت',
                onPressed: () => context.push('/stats'),
              ),
              _ProfileActionButton(
                icon: Icons.list_alt_outlined,
                label: 'فهرست‌های شخصی',
                onPressed: () => context.push('/lists'),
              ),
              _ProfileActionButton(
                icon: Icons.playlist_play,
                label: 'فهرست تماشا',
                onPressed: () => context.go('/watchlist'),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(fontSize: 13),
                  ),
                  onPressed: () async {
                    await ref.read(authStateProvider.notifier).logout();
                    await setGuestSession(ref, false);
                    if (context.mounted) context.go('/welcome');
                  },
                  child: const Text('خروج امن'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileActionButton extends StatelessWidget {
  const _ProfileActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        height: 40,
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(40),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            textStyle: const TextStyle(fontSize: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: onPressed,
          icon: Icon(icon, size: 18),
          label: Text(label),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    const Icon(Icons.check, size: 16, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: Text(value),
    );
  }
}
