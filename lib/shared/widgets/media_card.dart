import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/persian_digits.dart';
import '../../data/models/media_models.dart';
import '../../data/models/media_type.dart';
import 'poster_image.dart';

class MediaCard extends StatelessWidget {
  const MediaCard({
    super.key,
    required this.media,
    this.width = 120,
    this.progress,
    this.progressColor,
  });

  final MediaSummary media;
  final double width;
  final double? progress;
  final Color? progressColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width.isFinite ? width : null,
      child: InkWell(
        onTap: () {
          final path = media.mediaType == MediaType.movie
              ? '/movie/${media.id}'
              : '/series/${media.id}';
          context.push(path);
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 2 / 3,
              child: PosterImage(
                path: media.posterPath,
                progress: progress,
                progressColor: progressColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              media.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (media.releaseYear != null)
              Text(
                media.releaseYear!.fa,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.grey,
                    ),
              ),
          ],
        ),
      ),
    );
  }
}

class MediaHorizontalList extends StatelessWidget {
  const MediaHorizontalList({
    super.key,
    required this.title,
    required this.items,
    this.onMore,
  });

  final String title;
  final List<MediaSummary> items;
  final VoidCallback? onMore;

  static const double _cardWidth = 120;
  // پوستر 180 + فاصله 6 + دو خط متن + سال ≈ 236
  static const double _listHeight = 240;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (onMore != null)
                TextButton.icon(
                  onPressed: onMore,
                  icon: const Icon(Icons.chevron_left, size: 18),
                  iconAlignment: IconAlignment.end,
                  label: const Text('بیشتر'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: _listHeight,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) => SizedBox(
              width: _cardWidth,
              child: MediaCard(
                media: items[index],
                width: _cardWidth,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
