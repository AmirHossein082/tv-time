import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/persian_digits.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/create_personal_list_dialog.dart';
import '../../shared/widgets/guest_gate.dart';

class CustomListsScreen extends ConsumerStatefulWidget {
  const CustomListsScreen({super.key});

  @override
  ConsumerState<CustomListsScreen> createState() => _CustomListsScreenState();
}

class _CustomListsScreenState extends ConsumerState<CustomListsScreen> {
  Future<void> _createList(String userId) async {
    final name = await showCreatePersonalListDialog(context);
    if (!mounted || name == null || name.isEmpty) return;

    await ref.read(userDataRepositoryProvider).createCustomList(
          userId: userId,
          name: name,
        );
    if (!mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      bumpUserDataRevision(ref);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فهرست «$name» ساخته شد.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
  }

  Future<void> _renameList(String listId, String currentName) async {
    final name = await showRenamePersonalListDialog(
      context,
      currentName: currentName,
    );
    if (!mounted || name == null || name.isEmpty || name == currentName) {
      return;
    }

    await ref.read(userDataRepositoryProvider).renameCustomList(
          listId: listId,
          name: name,
        );
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      bumpUserDataRevision(ref);
    });
  }

  Future<void> _deleteList(String listId, String listName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف فهرست'),
        content: Text('فهرست «$listName» حذف شود؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(userDataRepositoryProvider).deleteCustomList(listId);
    bumpUserDataRevision(ref);
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = ref.watch(isGuestProvider);
    if (isGuest) {
      return const GuestGatePage(
        title: 'فهرست‌های شخصی',
        allowedHint: 'جستجو و مشاهده جزئیات آثار بدون ثبت‌نام.',
        memberHint:
            'ایجاد فهرست شخصی (مثلاً بهترین اکشن‌ها)، افزودن/حذف آثار و مدیریت لیست‌ها.',
      );
    }

    ref.watch(userDataRevisionProvider);
    final user = ref.watch(authStateProvider).valueOrNull!;
    final lists = ref.watch(userDataRepositoryProvider).getCustomLists(user.id);

    return Scaffold(
      appBar: AppBar(title: const Text('فهرست‌های شخصی')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createList(user.id),
        icon: const Icon(Icons.add),
        label: const Text('فهرست جدید'),
      ),
      body: lists.isEmpty
          ? _EmptyPersonalLists(onCreate: () => _createList(user.id))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: lists.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final list = lists[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text((index + 1).fa),
                    ),
                    title: Text(list.name),
                    subtitle: Text('${list.items.length.fa} اثر'),
                    onTap: () => context.push('/lists/${list.id}'),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        switch (value) {
                          case 'rename':
                            _renameList(list.id, list.name);
                          case 'delete':
                            _deleteList(list.id, list.name);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'rename',
                          child: Text('تغییر نام'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('حذف فهرست'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _EmptyPersonalLists extends StatelessWidget {
  const _EmptyPersonalLists({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 24),
        Icon(
          Icons.playlist_add,
          size: 72,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'هنوز فهرست شخصی نساخته‌اید',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        const Text(
          'می‌توانید فهرست‌هایی مثل بهترین فیلم‌های اکشن، '
          'سریال‌های موردعلاقه یا فیلم‌هایی که باید ببینید بسازید '
          'و آثار را به آن‌ها اضافه یا حذف کنید.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onCreate,
          icon: const Icon(Icons.add),
          label: const Text('ساخت فهرست شخصی'),
        ),
        const SizedBox(height: 24),
        Text(
          'نمونه‌ها',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        ...kPersonalListExamples.map(
          (example) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.lightbulb_outline),
            title: Text(example),
          ),
        ),
      ],
    );
  }
}
