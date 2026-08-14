import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/media_providers.dart';
import '../../shared/widgets/error_view.dart';
import '../../shared/widgets/guest_gate.dart';
import '../../shared/widgets/loading_view.dart';
import '../../shared/widgets/media_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeContentProvider);
    final isGuest = ref.watch(isGuestProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('TV Time'),
        actions: [
          if (isGuest)
            TextButton(
              onPressed: () => context.push('/auth/login'),
              child: const Text('ورود'),
            )
          else
            IconButton(
              tooltip: 'پروفایل',
              onPressed: () => context.go('/profile'),
              icon: const Icon(Icons.person),
            ),
        ],
      ),
      body: homeAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView.fromError(
          error,
          onRetry: () => ref.invalidate(homeContentProvider),
        ),
        data: (content) => RefreshIndicator(
          onRefresh: () async => ref.invalidate(homeContentProvider),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              const GuestModeBanner(),
              const SizedBox(height: 12),
              MediaHorizontalList(
                title: 'فیلم‌های محبوب',
                items: content.popularMovies,
                onMore: () => context.push('/home/category/popularMovies'),
              ),
              const SizedBox(height: 20),
              MediaHorizontalList(
                title: 'سریال‌های محبوب',
                items: content.popularSeries,
                onMore: () => context.push('/home/category/popularSeries'),
              ),
              const SizedBox(height: 20),
              MediaHorizontalList(
                title: 'آثار جدید',
                items: content.newMovies,
                onMore: () => context.push('/home/category/newMovies'),
              ),
              const SizedBox(height: 20),
              MediaHorizontalList(
                title: 'فیلم‌های دارای امتیاز بالا',
                items: content.topRatedMovies,
                onMore: () => context.push('/home/category/topRatedMovies'),
              ),
              const SizedBox(height: 20),
              MediaHorizontalList(
                title: 'سریال‌های دارای امتیاز بالا',
                items: content.topRatedSeries,
                onMore: () => context.push('/home/category/topRatedSeries'),
              ),
              const SizedBox(height: 20),
              MediaHorizontalList(
                title: 'پیشنهادی',
                items: content.onTheAirSeries,
                onMore: () => context.push('/home/category/onTheAirSeries'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
