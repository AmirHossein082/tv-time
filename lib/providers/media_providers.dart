import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/media_models.dart';
import '../data/models/search_params.dart';
import 'providers.dart';

enum HomeCategory {
  popularMovies,
  popularSeries,
  newMovies,
  topRatedMovies,
  topRatedSeries,
  onTheAirSeries,
}

extension HomeCategoryX on HomeCategory {
  String get title => switch (this) {
        HomeCategory.popularMovies => 'فیلم‌های محبوب',
        HomeCategory.popularSeries => 'سریال‌های محبوب',
        HomeCategory.newMovies => 'آثار جدید',
        HomeCategory.topRatedMovies => 'فیلم‌های دارای امتیاز بالا',
        HomeCategory.topRatedSeries => 'سریال‌های دارای امتیاز بالا',
        HomeCategory.onTheAirSeries => 'پیشنهادی',
      };
}

final homeCategoryProvider = FutureProvider.family<List<MediaSummary>,
    ({HomeCategory category, int page})>((ref, params) {
  final repository = ref.watch(mediaRepositoryProvider);
  return switch (params.category) {
    HomeCategory.popularMovies =>
      repository.getPopularMovies(page: params.page),
    HomeCategory.popularSeries =>
      repository.getPopularSeries(page: params.page),
    HomeCategory.newMovies =>
      repository.getNowPlayingMovies(page: params.page),
    HomeCategory.topRatedMovies =>
      repository.getTopRatedMovies(page: params.page),
    HomeCategory.topRatedSeries =>
      repository.getTopRatedSeries(page: params.page),
    HomeCategory.onTheAirSeries =>
      repository.getOnTheAirSeries(page: params.page),
  };
});

final homeContentProvider = FutureProvider<HomeContent>((ref) async {
  final repository = ref.watch(mediaRepositoryProvider);
  final results = await Future.wait([
    repository.getPopularMovies(),
    repository.getPopularSeries(),
    repository.getNowPlayingMovies(),
    repository.getTopRatedMovies(),
    repository.getTopRatedSeries(),
    repository.getOnTheAirSeries(),
  ]);

  return HomeContent(
    popularMovies: results[0],
    popularSeries: results[1],
    newMovies: results[2],
    topRatedMovies: results[3],
    topRatedSeries: results[4],
    onTheAirSeries: results[5],
  );
});

class HomeContent {
  const HomeContent({
    required this.popularMovies,
    required this.popularSeries,
    required this.newMovies,
    required this.topRatedMovies,
    required this.topRatedSeries,
    required this.onTheAirSeries,
  });

  final List<MediaSummary> popularMovies;
  final List<MediaSummary> popularSeries;
  final List<MediaSummary> newMovies;
  final List<MediaSummary> topRatedMovies;
  final List<MediaSummary> topRatedSeries;
  final List<MediaSummary> onTheAirSeries;
}

final searchParamsProvider = StateProvider<SearchParams>(
  (ref) => const SearchParams(),
);

final searchResultsProvider = FutureProvider<List<MediaSummary>>((ref) async {
  final params = ref.watch(searchParamsProvider);
  final repository = ref.watch(mediaRepositoryProvider);

  switch (params.mode) {
    case SearchMode.title:
    case SearchMode.actor:
    case SearchMode.director:
      if (params.query.trim().length < 2) return [];
      break;
    case SearchMode.genre:
      if (params.genreId == null) return [];
      break;
    case SearchMode.year:
      if (params.year == null) return [];
      break;
  }

  return repository.advancedSearch(params);
});

final movieDetailProvider =
    FutureProvider.family<MovieDetail, int>((ref, id) async {
  return ref.watch(mediaRepositoryProvider).getMovieDetail(id);
});

final seriesDetailProvider =
    FutureProvider.family<SeriesDetail, int>((ref, id) async {
  return ref.watch(mediaRepositoryProvider).getSeriesDetail(id);
});

final seasonEpisodesProvider = FutureProvider.family<List<EpisodeDetail>,
    ({int seriesId, int seasonNumber})>((ref, params) async {
  return ref.watch(mediaRepositoryProvider).getSeasonEpisodes(
        seriesId: params.seriesId,
        seasonNumber: params.seasonNumber,
      );
});
