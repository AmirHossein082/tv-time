import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/persian_digits.dart';
import '../../data/models/media_models.dart';
import '../../data/models/user_data_models.dart';
import '../../providers/media_providers.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/error_view.dart';
import '../../shared/widgets/guest_gate.dart';
import '../../shared/widgets/loading_view.dart';
import '../../shared/widgets/poster_image.dart';

class EpisodeDetailScreen extends ConsumerStatefulWidget {
  const EpisodeDetailScreen({
    super.key,
    required this.seriesId,
    required this.seasonNumber,
    required this.episodeNumber,
  });

  final int seriesId;
  final int seasonNumber;
  final int episodeNumber;

  @override
  ConsumerState<EpisodeDetailScreen> createState() =>
      _EpisodeDetailScreenState();
}

class _EpisodeDetailScreenState extends ConsumerState<EpisodeDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final episodesAsync = ref.watch(
      seasonEpisodesProvider(
        (seriesId: widget.seriesId, seasonNumber: widget.seasonNumber),
      ),
    );
    final user = ref.watch(authStateProvider).valueOrNull;
    final isGuest = ref.watch(isGuestProvider);
    final userDataRepo = ref.watch(userDataRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'فصل ${widget.seasonNumber.fa} · قسمت ${widget.episodeNumber.fa}',
        ),
      ),
      body: episodesAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView.fromError(error),
        data: (episodes) {
          EpisodeDetail? episode;
          for (final item in episodes) {
            if (item.episodeNumber == widget.episodeNumber) {
              episode = item;
              break;
            }
          }
          if (episode == null) {
            return const Center(child: Text('قسمت یافت نشد.'));
          }

          final isWatched = user != null &&
              userDataRepo.isEpisodeWatched(
                userId: user.id,
                seriesId: widget.seriesId,
                seasonNumber: episode.seasonNumber,
                episodeNumber: episode.episodeNumber,
              );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              PosterImage(
                path: episode.stillPath,
                width: double.infinity,
                height: 220,
                borderRadius: 12,
              ),
              const SizedBox(height: 16),
              Text(
                episode.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'فصل ${episode.seasonNumber.fa} · '
                'قسمت ${episode.episodeNumber.fa}',
              ),
              if (episode.airDate != null)
                Text('تاریخ انتشار: ${episode.airDate!.fa}'),
              if (episode.runtime != null)
                Text('مدت زمان: ${episode.runtime!.fa} دقیقه'),
              const SizedBox(height: 8),
              Chip(
                avatar: Icon(
                  isWatched ? Icons.check_circle : Icons.visibility_off,
                  size: 18,
                ),
                label: Text(
                  isWatched ? 'وضعیت: مشاهده شده' : 'وضعیت: مشاهده نشده',
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'خلاصه داستان',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                (episode.overview == null || episode.overview!.trim().isEmpty)
                    ? 'خلاصه‌ای برای این قسمت موجود نیست.'
                    : episode.overview!,
              ),
              const SizedBox(height: 24),
              if (isGuest)
                const MemberOnlyCard(
                  title: 'تغییر وضعیت مشاهده مخصوص اعضا است',
                  description:
                      'به‌عنوان مهمان جزئیات قسمت را می‌بینید. برای علامت‌گذاری مشاهده وارد شوید.',
                )
              else
                ElevatedButton.icon(
                  onPressed: () async {
                    await userDataRepo.toggleEpisodeWatched(
                      WatchedEpisode(
                        userId: user!.id,
                        seriesId: widget.seriesId,
                        seasonNumber: episode!.seasonNumber,
                        episodeNumber: episode.episodeNumber,
                        watchedAt: DateTime.now(),
                      ),
                    );
                    setState(() {});
                  },
                  icon: Icon(isWatched ? Icons.undo : Icons.check),
                  label: Text(
                    isWatched
                        ? 'لغو علامت مشاهده‌شده'
                        : 'علامت به‌عنوان مشاهده‌شده',
                  ),
                ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('بازگشت به لیست قسمت‌ها'),
              ),
            ],
          );
        },
      ),
    );
  }
}
