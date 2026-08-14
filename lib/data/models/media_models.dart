import 'package:equatable/equatable.dart';

import '../../core/constants/api_constants.dart';
import 'media_type.dart';

class MediaSummary extends Equatable {
  const MediaSummary({
    required this.id,
    required this.title,
    required this.mediaType,
    this.originalTitle,
    this.posterPath,
    this.backdropPath,
    this.overview,
    this.releaseYear,
    this.voteAverage,
    this.genreIds = const [],
  });

  final int id;
  final String title;
  final String? originalTitle;
  final MediaType mediaType;
  final String? posterPath;
  final String? backdropPath;
  final String? overview;
  final String? releaseYear;
  final double? voteAverage;
  final List<int> genreIds;

  String? get posterUrl => posterPath == null
      ? null
      : '${ApiConstants.tmdbImageBaseUrl}$posterPath';

  String? get backdropUrl => backdropPath == null
      ? null
      : '${ApiConstants.tmdbImageBaseUrl}$backdropPath';

  factory MediaSummary.fromMovieJson(Map<String, dynamic> json) {
    final releaseDate = json['release_date'] as String?;
    return MediaSummary(
      id: json['id'] as int,
      title: json['title'] as String? ?? 'بدون عنوان',
      originalTitle: json['original_title'] as String?,
      mediaType: MediaType.movie,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      overview: json['overview'] as String?,
      releaseYear: releaseDate != null && releaseDate.length >= 4
          ? releaseDate.substring(0, 4)
          : null,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      genreIds: (json['genre_ids'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          const [],
    );
  }

  factory MediaSummary.fromSeriesJson(Map<String, dynamic> json) {
    final firstAirDate = json['first_air_date'] as String?;
    return MediaSummary(
      id: json['id'] as int,
      title: json['name'] as String? ?? 'بدون عنوان',
      originalTitle: json['original_name'] as String?,
      mediaType: MediaType.series,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      overview: json['overview'] as String?,
      releaseYear: firstAirDate != null && firstAirDate.length >= 4
          ? firstAirDate.substring(0, 4)
          : null,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      genreIds: (json['genre_ids'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          const [],
    );
  }

  factory MediaSummary.fromSearchJson(Map<String, dynamic> json) {
    final mediaType = json['media_type'] as String?;
    if (mediaType == 'tv') {
      return MediaSummary.fromSeriesJson(json);
    }
    return MediaSummary.fromMovieJson(json);
  }

  @override
  List<Object?> get props => [id, mediaType];
}

class Genre extends Equatable {
  const Genre({required this.id, required this.name});

  final int id;
  final String name;

  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(id: json['id'] as int, name: json['name'] as String);
  }

  @override
  List<Object?> get props => [id];
}

class CastMember extends Equatable {
  const CastMember({
    required this.id,
    required this.name,
    this.character,
    this.profilePath,
  });

  final int id;
  final String name;
  final String? character;
  final String? profilePath;

  String? get profileUrl => profilePath == null
      ? null
      : '${ApiConstants.tmdbImageBaseUrl}$profilePath';

  factory CastMember.fromJson(Map<String, dynamic> json) {
    return CastMember(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'نامشخص',
      character: json['character'] as String?,
      profilePath: json['profile_path'] as String?,
    );
  }

  @override
  List<Object?> get props => [id];
}

class CrewMember extends Equatable {
  const CrewMember({required this.id, required this.name, required this.job});

  final int id;
  final String name;
  final String job;

  factory CrewMember.fromJson(Map<String, dynamic> json) {
    return CrewMember(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'نامشخص',
      job: json['job'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [id];
}

class MovieDetail extends Equatable {
  const MovieDetail({
    required this.id,
    required this.title,
    this.originalTitle,
    this.posterPath,
    this.backdropPath,
    this.overview,
    this.releaseDate,
    this.runtime,
    this.genres = const [],
    this.countries = const [],
    this.directors = const [],
    this.cast = const [],
    this.voteAverage,
    this.imdbId,
  });

  final int id;
  final String title;
  final String? originalTitle;
  final String? posterPath;
  final String? backdropPath;
  final String? overview;
  final String? releaseDate;
  final int? runtime;
  final List<Genre> genres;
  final List<String> countries;
  final List<String> directors;
  final List<CastMember> cast;
  final double? voteAverage;
  final String? imdbId;

  String? get posterUrl => posterPath == null
      ? null
      : '${ApiConstants.tmdbImageBaseUrl}$posterPath';

  factory MovieDetail.fromJson(Map<String, dynamic> json) {
    final credits = json['credits'] as Map<String, dynamic>?;
    final cast = (credits?['cast'] as List<dynamic>?)
            ?.map((e) => CastMember.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [];
    final crew = (credits?['crew'] as List<dynamic>?)
            ?.map((e) => CrewMember.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [];

    final countries = (json['production_countries'] as List<dynamic>?)
            ?.map((e) => (e as Map<String, dynamic>)['name'] as String)
            .toList() ??
        const [];

    return MovieDetail(
      id: json['id'] as int,
      title: json['title'] as String? ?? 'بدون عنوان',
      originalTitle: json['original_title'] as String?,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      overview: json['overview'] as String?,
      releaseDate: json['release_date'] as String?,
      runtime: json['runtime'] as int?,
      genres: (json['genres'] as List<dynamic>?)
              ?.map((e) => Genre.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      countries: countries,
      directors: crew
          .where((member) => member.job == 'Director')
          .map((member) => member.name)
          .toList(),
      cast: cast,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      imdbId: json['imdb_id'] as String?,
    );
  }

  @override
  List<Object?> get props => [id];
}

class SeriesDetail extends Equatable {
  const SeriesDetail({
    required this.id,
    required this.name,
    this.originalName,
    this.posterPath,
    this.backdropPath,
    this.overview,
    this.firstAirDate,
    this.lastAirDate,
    this.status,
    this.numberOfSeasons,
    this.numberOfEpisodes,
    this.genres = const [],
    this.cast = const [],
    this.voteAverage,
    this.seasons = const [],
  });

  final int id;
  final String name;
  final String? originalName;
  final String? posterPath;
  final String? backdropPath;
  final String? overview;
  final String? firstAirDate;
  final String? lastAirDate;
  final String? status;
  final int? numberOfSeasons;
  final int? numberOfEpisodes;
  final List<Genre> genres;
  final List<CastMember> cast;
  final double? voteAverage;
  final List<SeasonSummary> seasons;

  String? get posterUrl => posterPath == null
      ? null
      : '${ApiConstants.tmdbImageBaseUrl}$posterPath';

  factory SeriesDetail.fromJson(Map<String, dynamic> json) {
    final credits = json['credits'] as Map<String, dynamic>?;
    final cast = (credits?['cast'] as List<dynamic>?)
            ?.map((e) => CastMember.fromJson(e as Map<String, dynamic>))
            .toList() ??
        const [];

    return SeriesDetail(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'بدون عنوان',
      originalName: json['original_name'] as String?,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      overview: json['overview'] as String?,
      firstAirDate: json['first_air_date'] as String?,
      lastAirDate: json['last_air_date'] as String?,
      status: json['status'] as String?,
      numberOfSeasons: json['number_of_seasons'] as int?,
      numberOfEpisodes: json['number_of_episodes'] as int?,
      genres: (json['genres'] as List<dynamic>?)
              ?.map((e) => Genre.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      cast: cast,
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      seasons: (json['seasons'] as List<dynamic>?)
              ?.map((e) => SeasonSummary.fromJson(e as Map<String, dynamic>))
              .where((season) => season.seasonNumber > 0)
              .toList() ??
          const [],
    );
  }

  @override
  List<Object?> get props => [id];
}

class SeasonSummary extends Equatable {
  const SeasonSummary({
    required this.seasonNumber,
    required this.name,
    this.overview,
    this.posterPath,
    this.episodeCount,
    this.airDate,
  });

  final int seasonNumber;
  final String name;
  final String? overview;
  final String? posterPath;
  final int? episodeCount;
  final String? airDate;

  String? get posterUrl => posterPath == null
      ? null
      : '${ApiConstants.tmdbImageBaseUrl}$posterPath';

  factory SeasonSummary.fromJson(Map<String, dynamic> json) {
    return SeasonSummary(
      seasonNumber: json['season_number'] as int? ?? 0,
      name: json['name'] as String? ?? 'فصل',
      overview: json['overview'] as String?,
      posterPath: json['poster_path'] as String?,
      episodeCount: json['episode_count'] as int?,
      airDate: json['air_date'] as String?,
    );
  }

  @override
  List<Object?> get props => [seasonNumber];
}

class EpisodeDetail extends Equatable {
  const EpisodeDetail({
    required this.seasonNumber,
    required this.episodeNumber,
    required this.name,
    this.overview,
    this.airDate,
    this.runtime,
    this.stillPath,
  });

  final int seasonNumber;
  final int episodeNumber;
  final String name;
  final String? overview;
  final String? airDate;
  final int? runtime;
  final String? stillPath;

  String? get stillUrl => stillPath == null
      ? null
      : '${ApiConstants.tmdbImageBaseUrl}$stillPath';

  factory EpisodeDetail.fromJson(Map<String, dynamic> json) {
    return EpisodeDetail(
      seasonNumber: json['season_number'] as int? ?? 0,
      episodeNumber: json['episode_number'] as int? ?? 0,
      name: json['name'] as String? ?? 'قسمت',
      overview: json['overview'] as String?,
      airDate: json['air_date'] as String?,
      runtime: json['runtime'] as int?,
      stillPath: json['still_path'] as String?,
    );
  }

  @override
  List<Object?> get props => [seasonNumber, episodeNumber];
}
