import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/media_models.dart';
import '../../providers/media_providers.dart';
import '../../shared/widgets/error_view.dart';
import '../../shared/widgets/loading_view.dart';
import '../../shared/widgets/media_card.dart';

class HomeCategoryScreen extends ConsumerStatefulWidget {
  const HomeCategoryScreen({super.key, required this.category});

  final HomeCategory category;

  @override
  ConsumerState<HomeCategoryScreen> createState() => _HomeCategoryScreenState();
}

class _HomeCategoryScreenState extends ConsumerState<HomeCategoryScreen> {
  final _items = <MediaSummary>[];
  int _page = 1;
  bool _loadingMore = false;

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    try {
      final nextPage = _page + 1;
      final newItems = await ref.read(
        homeCategoryProvider(
          (category: widget.category, page: nextPage),
        ).future,
      );
      if (!mounted) return;
      setState(() {
        _page = nextPage;
        _items.addAll(
          newItems.where(
            (item) => !_items.any(
              (old) =>
                  old.id == item.id && old.mediaType == item.mediaType,
            ),
          ),
        );
      });
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstPage = ref.watch(
      homeCategoryProvider((category: widget.category, page: 1)),
    );

    return Scaffold(
      appBar: AppBar(title: Text(widget.category.title)),
      body: firstPage.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView.fromError(
          error,
          onRetry: () => ref.invalidate(
            homeCategoryProvider((category: widget.category, page: 1)),
          ),
        ),
        data: (initialItems) {
          if (_items.isEmpty) _items.addAll(initialItems);
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              childAspectRatio: .58,
            ),
            itemCount: _items.length + 1,
            itemBuilder: (context, index) {
              if (index < _items.length) {
                return MediaCard(media: _items[index], width: double.infinity);
              }
              return Center(
                child: OutlinedButton.icon(
                  onPressed: _loadingMore ? null : _loadMore,
                  icon: _loadingMore
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.expand_more),
                  label: const Text('نمایش آثار بیشتر'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
