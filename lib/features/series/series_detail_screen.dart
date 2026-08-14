import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/user_model.dart';
import '../../data/models/media_type.dart';
import '../../data/models/user_data_models.dart';
import '../../data/models/watch_status.dart';
import '../../providers/media_providers.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/error_view.dart';
import '../../shared/widgets/guest_gate.dart';
import '../../shared/widgets/loading_view.dart';
import '../../shared/widgets/poster_image.dart';
import '../../shared/widgets/review_tile.dart';
import '../../shared/widgets/star_rating.dart';

class SeriesDetailScreen extends ConsumerStatefulWidget {
  const SeriesDetailScreen({super.key, required this.id});

  final int id;

  @override
  ConsumerState<SeriesDetailScreen> createState() => _SeriesDetailScreenState();
}

class _SeriesDetailScreenState extends ConsumerState<SeriesDetailScreen> {
  final _reviewController = TextEditingController();
  bool _isSpoiler = false;
  int _userStars = 0;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Color _progressColor(SeriesProgressColor color) {
    return switch (color) {
      SeriesProgressColor.grey => Colors.grey,
      SeriesProgressColor.green => Colors.green,
      SeriesProgressColor.purple => Colors.purple,
      SeriesProgressColor.red => Colors.red,
      SeriesProgressColor.yellow => Colors.yellow,
    };
  }

  @override
  Widget build(BuildContext context) {
    final seriesAsync = ref.watch(seriesDetailProvider(widget.id));
    final user = ref.watch(authStateProvider).valueOrNull;
    final userDataRepo = ref.watch(userDataRepositoryProvider);

    return Scaffold(
      body: seriesAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView.fromError(
          error,
          onRetry: () => ref.invalidate(seriesDetailProvider(widget.id)),
        ),
        data: (series) {
          final userRating = user == null
              ? null
              : userDataRepo.getRating(
                  userId: user.id,
                  mediaId: series.id,
                  mediaType: MediaType.series,
                );
          final watchStatus = user == null
              ? null
              : userDataRepo.getWatchStatus(
                  userId: user.id,
                  mediaId: series.id,
                  mediaType: MediaType.series,
                );
          final progress = user == null
              ? null
              : userDataRepo.calculateSeriesProgress(
                  userId: user.id,
                  seriesId: series.id,
                  totalEpisodes: series.numberOfEpisodes ?? 0,
                  status: watchStatus?.status,
                );
          final reviews = userDataRepo.getReviewsForMedia(
            mediaId: series.id,
            mediaType: MediaType.series,
          );
          final starPercentages = userDataRepo.getStarPercentages(
            mediaId: series.id,
            mediaType: MediaType.series,
          );
          _userStars = userRating?.stars ?? _userStars;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: PosterImage(
                    path: series.backdropPath ?? series.posterPath,
                    height: 240,
                    fit: BoxFit.cover,
                    borderRadius: 0,
                    progress: progress?.percent,
                    progressColor: progress == null
                        ? null
                        : _progressColor(progress.color),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(series.name,
                          style: Theme.of(context).textTheme.headlineSmall),
                      if (progress != null)
                        Text(
                          'پیشرفت تماشا: ${progress.percent.toStringAsFixed(0)}% (${progress.watchedCount}/${progress.totalCount})',
                        ),
                      Text(
                        'امتیاز IMDb/TMDB: ${series.voteAverage?.toStringAsFixed(1) ?? '-'}',
                      ),
                      if (series.firstAirDate != null)
                        Text('شروع پخش: ${series.firstAirDate}'),
                      if (series.lastAirDate != null)
                        Text('پایان پخش: ${series.lastAirDate}'),
                      if (series.status != null) Text('وضعیت: ${series.status}'),
                      Text(
                        'فصل‌ها: ${series.numberOfSeasons ?? '-'} | قسمت‌ها: ${series.numberOfEpisodes ?? '-'}',
                      ),
                      if (series.genres.isNotEmpty)
                        Text('ژانر: ${series.genres.map((g) => g.name).join('، ')}'),
                      if (series.cast.isNotEmpty)
                        Text(
                          'بازیگران: ${series.cast.take(5).map((c) => c.name).join('، ')}',
                        ),
                      const SizedBox(height: 12),
                      Text(
                        'خلاصه داستان',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        (series.overview == null ||
                                series.overview!.trim().isEmpty)
                            ? 'خلاصه‌ای موجود نیست.'
                            : series.overview!,
                      ),
                      const SizedBox(height: 16),
                      Text('فصل‌ها',
                          style: Theme.of(context).textTheme.titleLarge),
                      ...series.seasons.map(
                        (season) => ListTile(
                          leading: PosterImage(
                            path: season.posterPath,
                            width: 48,
                            height: 72,
                          ),
                          title: Text(season.name),
                          subtitle: Text(
                            '${season.episodeCount ?? 0} قسمت',
                          ),
                          trailing: const Icon(Icons.chevron_left),
                          onTap: () => context.push(
                            '/series/${series.id}/season/${season.seasonNumber}',
                          ),
                        ),
                      ),
                      if (user != null) ...[
                        const SizedBox(height: 16),
                        Text('فعالیت شما (عضو)',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        _buildWatchStatusSection(user.id, watchStatus?.status),
                        const SizedBox(height: 12),
                        _buildWatchlistButtons(
                          user.id,
                          series.id,
                          series.name,
                          series.posterPath,
                        ),
                        const SizedBox(height: 12),
                        const Text('امتیاز شما:'),
                        StarRating(
                          value: _userStars,
                          onChanged: (stars) async {
                            await userDataRepo.setRating(
                              UserRating(
                                userId: user.id,
                                mediaId: series.id,
                                mediaType: MediaType.series,
                                stars: stars,
                                updatedAt: DateTime.now(),
                              ),
                            );
                            setState(() => _userStars = stars);
                          },
                        ),
                        const SizedBox(height: 8),
                        StarDistribution(percentages: starPercentages),
                        const SizedBox(height: 16),
                        _buildReviewForm(user),
                      ] else ...[
                        const SizedBox(height: 16),
                        Text('امتیاز کاربران اپ',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        StarDistribution(percentages: starPercentages),
                        const SizedBox(height: 16),
                        const MemberOnlyCard(
                          title: 'ثبت وضعیت، امتیاز و نظر مخصوص اعضا است',
                          description:
                              'به‌عنوان مهمان جزئیات سریال و فصل‌ها را می‌بینید. برای ثبت پیشرفت تماشا، امتیاز و نظر وارد شوید.',
                        ),
                      ],
                      const SizedBox(height: 16),
                      Text('نظرات',
                          style: Theme.of(context).textTheme.titleLarge),
                      if (reviews.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text('هنوز نظری ثبت نشده است.'),
                        ),
                      ...reviews.map((review) => ReviewTile(review: review)),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildWatchStatusSection(String userId, WatchStatus? current) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('وضعیت تماشا:'),
        Wrap(
          spacing: 8,
          children: WatchStatus.values.map((status) {
            return ChoiceChip(
              label: Text(status.label),
              selected: current == status,
              onSelected: (_) async {
                await ref.read(userDataRepositoryProvider).setWatchStatus(
                      UserMediaStatus(
                        userId: userId,
                        mediaId: widget.id,
                        mediaType: MediaType.series,
                        status: status,
                        updatedAt: DateTime.now(),
                      ),
                    );
                setState(() {});
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildWatchlistButtons(
    String userId,
    int mediaId,
    String title,
    String? posterPath,
  ) {
    final repo = ref.read(userDataRepositoryProvider);
    final item = CustomListItem(
      mediaId: mediaId,
      mediaType: MediaType.series,
      title: title,
      posterPath: posterPath,
    );

    return Wrap(
      spacing: 8,
      children: WatchlistCategory.values.map((category) {
        final isAdded = repo.isInWatchlist(
          userId: userId,
          mediaId: mediaId,
          mediaType: MediaType.series,
          category: category,
        );
        return FilterChip(
          label: Text(category.label),
          selected: isAdded,
          onSelected: (_) async {
            if (isAdded) {
              await repo.removeFromWatchlist(
                userId: userId,
                mediaId: mediaId,
                mediaType: MediaType.series,
                category: category,
              );
            } else {
              await repo.addToWatchlist(
                userId: userId,
                item: item,
                category: category,
              );
            }
            setState(() {});
          },
        );
      }).toList(),
    );
  }

  Widget _buildReviewForm(AppUser user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _reviewController,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'نظر خود را بنویسید...'),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _isSpoiler,
          onChanged: (value) => setState(() => _isSpoiler = value ?? false),
          title: const Text('این نظر حاوی اسپویلر است'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_reviewController.text.trim().isEmpty) return;
            await ref.read(userDataRepositoryProvider).addReview(
                  Review(
                    id: const Uuid().v4(),
                    userId: user.id,
                    username: user.username,
                    mediaId: widget.id,
                    mediaType: MediaType.series,
                    content: _reviewController.text.trim(),
                    createdAt: DateTime.now(),
                    avatarPath: user.avatarPath,
                    isSpoiler: _isSpoiler,
                  ),
                );
            _reviewController.clear();
            setState(() => _isSpoiler = false);
          },
          child: const Text('ثبت نظر'),
        ),
      ],
    );
  }
}
