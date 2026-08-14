import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

class MovieDetailScreen extends ConsumerStatefulWidget {
  const MovieDetailScreen({super.key, required this.id});

  final int id;

  @override
  ConsumerState<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends ConsumerState<MovieDetailScreen> {
  final _reviewController = TextEditingController();
  bool _isSpoiler = false;
  int _userStars = 0;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final movieAsync = ref.watch(movieDetailProvider(widget.id));
    final user = ref.watch(authStateProvider).valueOrNull;
    final userDataRepo = ref.watch(userDataRepositoryProvider);

    return Scaffold(
      body: movieAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView.fromError(
          error,
          onRetry: () => ref.invalidate(movieDetailProvider(widget.id)),
        ),
        data: (movie) {
          final userRating = user == null
              ? null
              : userDataRepo.getRating(
                  userId: user.id,
                  mediaId: movie.id,
                  mediaType: MediaType.movie,
                );
          final watchStatus = user == null
              ? null
              : userDataRepo.getWatchStatus(
                  userId: user.id,
                  mediaId: movie.id,
                  mediaType: MediaType.movie,
                );
          final reviews = userDataRepo.getReviewsForMedia(
            mediaId: movie.id,
            mediaType: MediaType.movie,
          );
          final starPercentages = userDataRepo.getStarPercentages(
            mediaId: movie.id,
            mediaType: MediaType.movie,
          );
          _userStars = userRating?.stars ?? _userStars;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: PosterImage(
                    path: movie.backdropPath ?? movie.posterPath,
                    height: 240,
                    fit: BoxFit.cover,
                    borderRadius: 0,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(movie.title,
                          style: Theme.of(context).textTheme.headlineSmall),
                      if (movie.originalTitle != null)
                        Text('عنوان اصلی: ${movie.originalTitle}'),
                      const SizedBox(height: 8),
                      Text('امتیاز IMDb/TMDB: ${movie.voteAverage?.toStringAsFixed(1) ?? '-'}'),
                      if (movie.releaseDate != null)
                        Text('سال انتشار: ${movie.releaseDate}'),
                      if (movie.runtime != null)
                        Text('مدت زمان: ${movie.runtime} دقیقه'),
                      if (movie.genres.isNotEmpty)
                        Text('ژانر: ${movie.genres.map((g) => g.name).join('، ')}'),
                      if (movie.countries.isNotEmpty)
                        Text('کشور: ${movie.countries.join('، ')}'),
                      if (movie.directors.isNotEmpty)
                        Text('کارگردان: ${movie.directors.join('، ')}'),
                      if (movie.cast.isNotEmpty)
                        Text(
                          'بازیگران: ${movie.cast.take(5).map((c) => c.name).join('، ')}',
                        ),
                      const SizedBox(height: 12),
                      Text(
                        'خلاصه داستان',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        (movie.overview == null || movie.overview!.trim().isEmpty)
                            ? 'خلاصه‌ای موجود نیست.'
                            : movie.overview!,
                      ),
                      const SizedBox(height: 16),
                      // امتیاز کاربران اپ برای همه قابل مشاهده است
                      Text('امتیاز کاربران اپ',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      StarDistribution(percentages: starPercentages),
                      const SizedBox(height: 16),
                      if (user != null) ...[
                        Text('فعالیت شما (عضو)',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        _buildWatchStatusSection(user.id, watchStatus?.status),
                        const SizedBox(height: 12),
                        _buildWatchlistButtons(user.id, movie.id, movie.title,
                            movie.posterPath),
                        const SizedBox(height: 12),
                        const Text('امتیاز شما:'),
                        StarRating(
                          value: _userStars,
                          onChanged: (stars) async {
                            await userDataRepo.setRating(
                              UserRating(
                                userId: user.id,
                                mediaId: movie.id,
                                mediaType: MediaType.movie,
                                stars: stars,
                                updatedAt: DateTime.now(),
                              ),
                            );
                            setState(() => _userStars = stars);
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildReviewForm(user),
                      ] else
                        const MemberOnlyCard(
                          title: 'ثبت وضعیت، امتیاز و نظر مخصوص اعضا است',
                          description:
                              'به‌عنوان مهمان جزئیات فیلم را می‌بینید. برای ثبت وضعیت تماشا، افزودن به فهرست، امتیاز و نظر وارد شوید.',
                        ),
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
                        mediaType: MediaType.movie,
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
      mediaType: MediaType.movie,
      title: title,
      posterPath: posterPath,
    );

    return Wrap(
      spacing: 8,
      children: WatchlistCategory.values.map((category) {
        final isAdded = repo.isInWatchlist(
          userId: userId,
          mediaId: mediaId,
          mediaType: MediaType.movie,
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
                mediaType: MediaType.movie,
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
          decoration: const InputDecoration(
            hintText: 'نظر خود را بنویسید...',
          ),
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
                    mediaType: MediaType.movie,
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
