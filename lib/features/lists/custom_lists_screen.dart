import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/persian_digits.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/guest_gate.dart';

class CustomListsScreen extends ConsumerStatefulWidget {
  const CustomListsScreen({super.key});

  @override
  ConsumerState<CustomListsScreen> createState() => _CustomListsScreenState();
}

class _CustomListsScreenState extends ConsumerState<CustomListsScreen> {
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

    final user = ref.watch(authStateProvider).valueOrNull!;
    final lists = ref.watch(userDataRepositoryProvider).getCustomLists(user.id);

    return Scaffold(
      appBar: AppBar(title: const Text('فهرست‌های شخصی')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _createList(user.id),
        child: const Icon(Icons.add),
      ),
      body: lists.isEmpty
          ? const Center(child: Text('هنوز فهرستی ایجاد نکرده‌اید.'))
          : ListView.builder(
              itemCount: lists.length,
              itemBuilder: (context, index) {
                final list = lists[index];
                return ListTile(
                  title: Text(list.name),
                  subtitle: Text('${list.items.length.fa} اثر'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      await ref
                          .read(userDataRepositoryProvider)
                          .deleteCustomList(list.id);
                      setState(() {});
                    },
                  ),
                  onTap: () => context.push('/lists/${list.id}'),
                );
              },
            ),
    );
  }

  Future<void> _createList(String userId) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('فهرست جدید'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'نام فهرست'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('انصراف'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('ایجاد'),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;

    await ref.read(userDataRepositoryProvider).createCustomList(
          userId: userId,
          name: name,
        );
    setState(() {});
  }
}
