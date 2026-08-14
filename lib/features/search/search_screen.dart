import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/persian_digits.dart';
import '../../data/models/media_models.dart';
import '../../data/models/search_params.dart';
import '../../providers/media_providers.dart';
import '../../shared/widgets/error_view.dart';
import '../../shared/widgets/guest_gate.dart';
import '../../shared/widgets/loading_view.dart';
import '../../shared/widgets/media_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _updateParams(SearchParams Function(SearchParams) updater) {
    final current = ref.read(searchParamsProvider);
    ref.read(searchParamsProvider.notifier).state = updater(current);
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(AppConstants.searchDebounce, () {
      if (!mounted) return;
      final mode = ref.read(searchParamsProvider).mode;
      final trimmed = value.trim();
      _updateParams(
        (p) => p.copyWith(
          query: trimmed,
          year: mode == SearchMode.year ? int.tryParse(trimmed.en) : null,
          clearYear: mode != SearchMode.year,
        ),
      );
    });
  }

  String get _hint {
    final mode = ref.watch(searchParamsProvider).mode;
    return switch (mode) {
      SearchMode.title => 'نام فیلم یا سریال...',
      SearchMode.actor => 'نام بازیگر (انگلیسی بهتر است)...',
      SearchMode.director => 'نام کارگردان (انگلیسی بهتر است)...',
      SearchMode.genre => 'ژانر را از لیست انتخاب کنید',
      SearchMode.year => 'سال انتشار (مثلاً ۲۰۲۰)',
    };
  }

  @override
  Widget build(BuildContext context) {
    final resultsAsync = ref.watch(searchResultsProvider);
    final params = ref.watch(searchParamsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('جستجو')),
      body: Column(
        children: [
          const GuestModeBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: SearchMode.values.map((mode) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(mode.label),
                      selected: params.mode == mode,
                      onSelected: (_) {
                        _debounce?.cancel();
                        _controller.clear();
                        ref.read(searchParamsProvider.notifier).state =
                            SearchParams(mode: mode);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          if (params.mode == SearchMode.genre)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: DropdownButtonFormField<int>(
                key: ValueKey(params.genreId),
                initialValue: params.genreId,
                decoration: const InputDecoration(labelText: 'ژانر'),
                items: tmdbGenres
                    .map(
                      (g) => DropdownMenuItem(
                        value: g.id,
                        child: Text(g.name),
                      ),
                    )
                    .toList(),
                onChanged: (id) {
                  if (id == null) return;
                  _updateParams((p) => p.copyWith(genreId: id));
                },
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _controller,
                onChanged: _onQueryChanged,
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  _debounce?.cancel();
                  final mode = ref.read(searchParamsProvider).mode;
                  final trimmed = value.trim();
                  _updateParams(
                    (p) => p.copyWith(
                      query: trimmed,
                      year: mode == SearchMode.year
                          ? int.tryParse(trimmed.en)
                          : null,
                    ),
                  );
                },
                keyboardType: params.mode == SearchMode.year
                    ? TextInputType.number
                    : TextInputType.text,
                decoration: InputDecoration(
                  hintText: _hint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _controller.clear();
                            _updateParams(
                              (p) => p.copyWith(query: '', clearYear: true),
                            );
                            setState(() {});
                          },
                        ),
                ),
              ),
            ),
          Expanded(child: _buildResults(resultsAsync, params)),
        ],
      ),
    );
  }

  Widget _buildResults(
    AsyncValue<List<MediaSummary>> resultsAsync,
    SearchParams params,
  ) {
    final needsInput = switch (params.mode) {
      SearchMode.title || SearchMode.actor || SearchMode.director =>
        params.query.trim().length < 2,
      SearchMode.genre => params.genreId == null,
      SearchMode.year => params.year == null,
    };

    if (needsInput) {
      return Center(
        child: Text(
          params.mode == SearchMode.genre
              ? 'یک ژانر انتخاب کنید.'
              : params.mode == SearchMode.year
                  ? 'سال را وارد کنید (مثلاً ۲۰۲۰).'
                  : 'حداقل ۲ حرف وارد کنید.',
        ),
      );
    }

    return resultsAsync.when(
      loading: () => const LoadingView(message: 'در حال جستجو...'),
      error: (error, _) => ErrorView.fromError(
        error,
        onRetry: () => ref.invalidate(searchResultsProvider),
      ),
      data: (results) {
        if (results.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'نتیجه‌ای یافت نشد.\nبرای نتیجه بهتر، عنوان را انگلیسی وارد کنید.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            // عرض/ارتفاع ≈ 0.55 → فضای کافی برای پوستر + عنوان
            childAspectRatio: 0.58,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: results.length,
          itemBuilder: (context, index) {
            return LayoutBuilder(
              builder: (context, constraints) {
                return MediaCard(
                  media: results[index],
                  width: constraints.maxWidth,
                );
              },
            );
          },
        );
      },
    );
  }
}
