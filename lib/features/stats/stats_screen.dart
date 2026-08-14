import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/persian_digits.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/guest_gate.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuest = ref.watch(isGuestProvider);
    if (isGuest) {
      return const GuestGatePage(
        title: 'آمار فعالیت',
        allowedHint:
            'جستجو و مشاهده جزئیات فیلم/سریال و آثار محبوب بدون ثبت‌نام.',
        memberHint:
            'مشاهده تعداد فیلم/سریال/قسمت دیده‌شده، زمان تماشا، میانگین امتیاز و ژانر مورد علاقه.',
      );
    }

    final user = ref.watch(authStateProvider).valueOrNull!;
    final repo = ref.watch(userDataRepositoryProvider);
    final statuses = repo.getAllWatchStatuses(user.id);
    final ratings = repo.getUserRatings(user.id);
    final stats = repo.calculateStats(
      userId: user.id,
      statuses: statuses,
      ratings: ratings,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('آمار فعالیت')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _StatCard(
            title: 'فیلم‌های تماشا شده',
            value: stats.watchedMovies.fa,
            icon: Icons.movie,
          ),
          _StatCard(
            title: 'سریال‌های تماشا شده',
            value: stats.watchedSeries.fa,
            icon: Icons.tv,
          ),
          _StatCard(
            title: 'قسمت‌های تماشا شده',
            value: stats.watchedEpisodes.fa,
            icon: Icons.play_circle,
          ),
          _StatCard(
            title: 'زمان تقریبی تماشا',
            value: '${stats.estimatedWatchMinutes.fa} دقیقه',
            icon: Icons.timer,
          ),
          _StatCard(
            title: 'میانگین امتیازهای ثبت‌شده',
            value: stats.averageRating.faFixed(1),
            icon: Icons.star,
          ),
          _StatCard(
            title: 'ژانر مورد علاقه',
            value: stats.favoriteGenre,
            icon: Icons.category,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        trailing: Text(
          value,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
