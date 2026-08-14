enum MediaType { movie, series }

extension MediaTypeX on MediaType {
  String get label => switch (this) {
        MediaType.movie => 'فیلم',
        MediaType.series => 'سریال',
      };

  String get apiValue => switch (this) {
        MediaType.movie => 'movie',
        MediaType.series => 'tv',
      };
}
