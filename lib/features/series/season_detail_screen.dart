import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/persian_digits.dart';
import '../../data/models/user_data_models.dart';
import '../../providers/media_providers.dart';
import '../../providers/providers.dart';
import '../../shared/widgets/error_view.dart';
import '../../shared/widgets/guest_gate.dart';
import '../../shared/widgets/loading_view.dart';
import '../../shared/widgets/poster_image.dart';

class SeasonDetailScreen extends ConsumerStatefulWidget {
  const SeasonDetailScreen({
    super.key,
    required this.seriesId,
    required this.seasonNumber,
  });

  final int seriesId;
  final int seasonNumber;

  @override
  ConsumerState<SeasonDetailScreen> createState() => _SeasonDetailScreenState();
}

class _SeasonDetailScreenState extends ConsumerState<SeasonDetailScreen> {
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
    final watchedEpisodes = user == null
        ? <WatchedEpisode>[]
        : userDataRepo.getWatchedEpisodes(user.id, widget.seriesId);

    return Scaffold(
      appBar: AppBar(
        title: Text('فصل ${widget.seasonNumber.fa}'),
      ),
      body: episodesAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView.fromError(
          error,
          onRetry: () => ref.invalidate(
            seasonEpisodesProvider(
              (seriesId: widget.seriesId, seasonNumber: widget.seasonNumber),
            ),
          ),
        ),
        data: (episodes) {
          final watchedCount = episodes.where((episode) {
            return watchedEpisodes.any(
              (watched) =>
                  watched.seasonNumber == episode.seasonNumber &&
                  watched.episodeNumber == episode.episodeNumber,
            );
          }).length;

          return Column(
            children: [
              if (isGuest)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: MemberOnlyCard(
                    title: 'علامت‌گذاری قسمت‌ها فقط برای اعضا',
                    description:
                        'روی هر قسمت بزنید تا جزئیات کامل را ببینید. برای ثبت مشاهده وارد شوید.',
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'قسمت‌های دیده‌شده: ${watchedCount.fa} / '
                    '${episodes.length.fa}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  itemCount: episodes.length,
                  itemBuilder: (context, index) {
                    final episode = episodes[index];
                    final isWatched = user != null &&
                        userDataRepo.isEpisodeWatched(
                          userId: user.id,
                          seriesId: widget.seriesId,
                          seasonNumber: episode.seasonNumber,
                          episodeNumber: episode.episodeNumber,
                        );

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: ListTile(
                        onTap: () async {
                          await context.push(
                            '/series/${widget.seriesId}/season/${widget.seasonNumber}/episode/${episode.episodeNumber}',
                          );
                          setState(() {});
                        },
                        leading: PosterImage(
                          path: episode.stillPath,
                          width: 80,
                          height: 45,
                          borderRadius: 8,
                        ),
                        title: Text(
                          'قسمت ${episode.episodeNumber.fa}: ${episode.name}',
                        ),
                        subtitle: Text(
                          [
                            if (episode.airDate != null)
                              'تاریخ: ${episode.airDate!.fa}',
                            if (episode.runtime != null)
                              'مدت: ${episode.runtime!.fa} دقیقه',
                            isWatched ? 'وضعیت: مشاهده شده' : 'وضعیت: مشاهده نشده',
                          ].join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_left),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
