import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/media_type.dart';
import '../../data/models/watch_status.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/guest_gate.dart';
import '../../shared/widgets/poster_image.dart';

class WatchlistScreen extends ConsumerStatefulWidget {
  const WatchlistScreen({super.key});

  @override
  ConsumerState<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends ConsumerState<WatchlistScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: WatchlistCategory.values.length,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = ref.watch(isGuestProvider);
    if (isGuest) {
      return const GuestGatePage(
        title: 'فهرست تماشا',
        allowedHint:
            'جستجوی فیلم و سریال، مشاهده جزئیات آثار محبوب، و دیدن فصل‌ها و قسمت‌ها.',
        memberHint:
            'افزودن به فهرست تماشا، دسته‌بندی (در حال تماشا / دیده‌شده / بعداً / علاقه‌مندی‌ها)، و مدیریت لیست شخصی.',
      );
    }

    final user = ref.watch(authStateProvider).valueOrNull!;
    final repo = ref.watch(userDataRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('فهرست تماشا'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: WatchlistCategory.values
              .map((category) => Tab(text: category.label))
              .toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: WatchlistCategory.values.map((category) {
          final items = repo.getWatchlistItems(
            userId: user.id,
            category: category,
          );

          if (items.isEmpty) {
            return const Center(child: Text('فهرست خالی است.'));
          }

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                leading: PosterImage(
                  path: item.posterPath,
                  width: 48,
                  height: 72,
                ),
                title: Text(item.title),
                subtitle: Text(item.mediaType.label),
                onTap: () {
                  final path = item.mediaType == MediaType.movie
                      ? '/movie/${item.mediaId}'
                      : '/series/${item.mediaId}';
                  context.push(path);
                },
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    await repo.removeFromWatchlist(
                      userId: user.id,
                      mediaId: item.mediaId,
                      mediaType: item.mediaType,
                      category: category,
                    );
                    setState(() {});
                  },
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}
