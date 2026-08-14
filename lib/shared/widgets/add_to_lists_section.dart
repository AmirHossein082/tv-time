import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/user_data_models.dart';
import '../../data/models/watch_status.dart';
import '../../providers/providers.dart';
import 'create_personal_list_dialog.dart';

class AddToListsSection extends ConsumerWidget {
  const AddToListsSection({
    super.key,
    required this.userId,
    required this.item,
    required this.onChanged,
  });

  final String userId;
  final CustomListItem item;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(userDataRevisionProvider);
    final repo = ref.watch(userDataRepositoryProvider);
    final customLists = repo.getCustomLists(userId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'افزودن به فهرست',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: WatchlistCategory.values.map((category) {
            final isAdded = repo.isInWatchlist(
              userId: userId,
              mediaId: item.mediaId,
              mediaType: item.mediaType,
              category: category,
            );
            return FilterChip(
              label: Text(category.label),
              selected: isAdded,
              onSelected: (_) async {
                if (isAdded) {
                  await repo.removeFromWatchlist(
                    userId: userId,
                    mediaId: item.mediaId,
                    mediaType: item.mediaType,
                    category: category,
                  );
                } else {
                  await repo.addToWatchlist(
                    userId: userId,
                    item: item,
                    category: category,
                  );
                }
                bumpUserDataRevision(ref);
                onChanged();
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                'فهرست‌های شخصی',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            TextButton.icon(
              onPressed: () => _createList(context, ref),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('فهرست جدید'),
            ),
          ],
        ),
        if (customLists.isEmpty)
          const Text(
            'هنوز فهرست شخصی نساخته‌اید. با «فهرست جدید» بسازید '
            '(مثلاً بهترین فیلم‌های اکشن).',
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: customLists.map((list) {
              final isAdded = repo.isInCustomList(
                listId: list.id,
                mediaId: item.mediaId,
                mediaType: item.mediaType,
              );
              return FilterChip(
                label: Text(list.name),
                selected: isAdded,
                onSelected: (_) async {
                  if (isAdded) {
                    await repo.removeFromCustomList(
                      listId: list.id,
                      mediaId: item.mediaId,
                      mediaType: item.mediaType,
                    );
                  } else {
                    await repo.addToCustomList(listId: list.id, item: item);
                  }
                  bumpUserDataRevision(ref);
                  onChanged();
                },
              );
            }).toList(),
          ),
      ],
    );
  }

  Future<void> _createList(BuildContext context, WidgetRef ref) async {
    final name = await showCreatePersonalListDialog(context);
    if (!context.mounted || name == null || name.isEmpty) return;

    final list = await ref.read(userDataRepositoryProvider).createCustomList(
          userId: userId,
          name: name,
        );
    await ref.read(userDataRepositoryProvider).addToCustomList(
          listId: list.id,
          item: item,
        );
    if (!context.mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      bumpUserDataRevision(ref);
      onChanged();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فهرست «$name» ساخته شد و اثر به آن اضافه شد.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
  }
}
