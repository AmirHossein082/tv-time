import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/persian_digits.dart';
import '../../data/models/media_type.dart';
import '../../data/models/watch_status.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/create_personal_list_dialog.dart';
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

  Future<void> _createPersonalList(String userId) async {
    final name = await showCreatePersonalListDialog(context);
    if (!mounted || name == null || name.isEmpty) return;

    final list = await ref.read(userDataRepositoryProvider).createCustomList(
          userId: userId,
          name: name,
        );
    if (!mounted) return;

    // بعد از بسته شدن کامل دیالوگ، بازسازی و ناوبری انجام شود
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      bumpUserDataRevision(ref);
      context.push('/lists/${list.id}');
    });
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

    ref.watch(userDataRevisionProvider);
    final user = ref.watch(authStateProvider).valueOrNull!;
    final repo = ref.watch(userDataRepositoryProvider);
    final personalLists = repo.getCustomLists(user.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('فهرست‌ها'),
        actions: [
          TextButton(
            onPressed: () => context.push('/lists'),
            child: const Text('شخصی'),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: WatchlistCategory.values
              .map((category) => Tab(text: category.label))
              .toList(),
        ),
      ),
      body: Column(
        children: [
          Material(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: ListTile(
              leading: const Icon(Icons.playlist_add_check),
              title: const Text('فهرست‌های شخصی'),
              subtitle: Text(
                personalLists.isEmpty
                    ? 'هنوز فهرستی نساخته‌اید'
                    : '${personalLists.length.fa} فهرست',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'فهرست جدید',
                    onPressed: () => _createPersonalList(user.id),
                    icon: const Icon(Icons.add),
                  ),
                  const Icon(Icons.chevron_left),
                ],
              ),
              onTap: () => context.push('/lists'),
            ),
          ),
          if (personalLists.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                scrollDirection: Axis.horizontal,
                itemCount: personalLists.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final list = personalLists[index];
                  return ActionChip(
                    avatar: const Icon(Icons.list_alt, size: 18),
                    label: Text(
                      '${list.name} (${list.items.length.fa})',
                    ),
                    onPressed: () => context.push('/lists/${list.id}'),
                  );
                },
              ),
            ),
          Expanded(
            child: TabBarView(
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
                          bumpUserDataRevision(ref);
                        },
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
