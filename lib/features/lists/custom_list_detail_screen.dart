import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/persian_digits.dart';
import '../../data/models/media_type.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/create_personal_list_dialog.dart';
import '../../shared/widgets/guest_gate.dart';
import '../../shared/widgets/poster_image.dart';

class CustomListDetailScreen extends ConsumerStatefulWidget {
  const CustomListDetailScreen({super.key, required this.listId});

  final String listId;

  @override
  ConsumerState<CustomListDetailScreen> createState() =>
      _CustomListDetailScreenState();
}

class _CustomListDetailScreenState extends ConsumerState<CustomListDetailScreen> {
  Future<void> _rename(String currentName) async {
    final name = await showRenamePersonalListDialog(
      context,
      currentName: currentName,
    );
    if (!mounted || name == null || name.isEmpty || name == currentName) {
      return;
    }

    await ref.read(userDataRepositoryProvider).renameCustomList(
          listId: widget.listId,
          name: name,
        );
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      bumpUserDataRevision(ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = ref.watch(isGuestProvider);
    if (isGuest) {
      return const GuestGatePage(
        title: 'فهرست شخصی',
        allowedHint: 'مرور آثار عمومی بدون فهرست شخصی.',
        memberHint: 'مشاهده و مدیریت آیتم‌های فهرست‌های شخصی خودتان.',
      );
    }

    ref.watch(userDataRevisionProvider);
    final user = ref.watch(authStateProvider).valueOrNull!;
    final lists = ref.watch(userDataRepositoryProvider).getCustomLists(user.id);
    final list = lists.where((item) => item.id == widget.listId).firstOrNull;

    if (list == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('فهرست شخصی')),
        body: const Center(child: Text('فهرست یافت نشد.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(list.name),
        actions: [
          IconButton(
            tooltip: 'تغییر نام',
            onPressed: () => _rename(list.name),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: list.items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.movie_filter_outlined, size: 56),
                    const SizedBox(height: 12),
                    Text(
                      'این فهرست خالی است',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'از صفحه جزئیات فیلم یا سریال، بخش «افزودن به فهرست» '
                      'را باز کنید و این فهرست را انتخاب کنید.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () => context.go('/home'),
                      child: const Text('رفتن به خانه'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: list.items.length,
              itemBuilder: (context, index) {
                final item = list.items[index];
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
                    tooltip: 'حذف از فهرست',
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () async {
                      await ref
                          .read(userDataRepositoryProvider)
                          .removeFromCustomList(
                            listId: list.id,
                            mediaId: item.mediaId,
                            mediaType: item.mediaType,
                          );
                      bumpUserDataRevision(ref);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '«${item.title}» از فهرست حذف شد.',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      bottomNavigationBar: list.items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  '${list.items.length.fa} اثر در این فهرست',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ),
    );
  }
}
