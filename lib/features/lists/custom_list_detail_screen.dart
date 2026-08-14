import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/media_type.dart';
import '../../providers/providers.dart';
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

    final user = ref.watch(authStateProvider).valueOrNull!;
    final lists = ref.watch(userDataRepositoryProvider).getCustomLists(user.id);
    final list = lists.where((item) => item.id == widget.listId).firstOrNull;

    if (list == null) {
      return const Scaffold(
        body: Center(child: Text('فهرست یافت نشد.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(list.name)),
      body: list.items.isEmpty
          ? const Center(child: Text('این فهرست خالی است.'))
          : ListView.builder(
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
                      setState(() {});
                    },
                  ),
                );
              },
            ),
    );
  }
}
