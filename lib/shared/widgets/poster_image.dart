import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/constants/api_constants.dart';

class PosterImage extends StatelessWidget {
  const PosterImage({
    super.key,
    this.path,
    this.width,
    this.height,
    this.borderRadius = 12,
    this.fit = BoxFit.cover,
    this.progress,
    this.progressColor,
  });

  final String? path;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;
  final double? progress;
  final Color? progressColor;

  String? get _url =>
      path == null ? null : '${ApiConstants.tmdbImageBaseUrl}$path';

  @override
  Widget build(BuildContext context) {
    final w = (width != null && width!.isFinite) ? width : null;
    final h = (height != null && height!.isFinite) ? height : null;

    Widget placeholder({required Widget child}) {
      return Container(
        width: w,
        height: h,
        color: Colors.grey.shade800,
        alignment: Alignment.center,
        child: child,
      );
    }

    final image = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: _url == null
          ? placeholder(child: const Icon(Icons.movie, color: Colors.white54))
          : CachedNetworkImage(
              imageUrl: _url!,
              width: w,
              height: h,
              fit: fit,
              placeholder: (_, _) => placeholder(
                child: const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              errorWidget: (_, _, _) => placeholder(
                child: const Icon(Icons.broken_image, color: Colors.white54),
              ),
            ),
    );

    final sized = (w == null && h == null)
        ? SizedBox.expand(child: image)
        : image;

    if (progress == null) return sized;

    return Stack(
      fit: StackFit.expand,
      children: [
        sized,
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(borderRadius),
            ),
            child: LinearProgressIndicator(
              value: progress!.clamp(0, 100) / 100,
              minHeight: 4,
              backgroundColor: Colors.black45,
              color: progressColor ?? Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }
}
