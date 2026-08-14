import '../datasources/remote/tmdb_remote_datasource.dart';
import '../models/media_models.dart';
import '../models/search_params.dart';

abstract class MediaRepository {
  Future<List<MediaSummary>> search(String query);
  Future<List<MediaSummary>> advancedSearch(SearchParams params);
  Future<MovieDetail> getMovieDetail(int id);
  Future<SeriesDetail> getSeriesDetail(int id);
  Future<List<EpisodeDetail>> getSeasonEpisodes({
    required int seriesId,
    required int seasonNumber,
  });
  Future<List<MediaSummary>> getPopularMovies({int page = 1});
  Future<List<MediaSummary>> getPopularSeries({int page = 1});
  Future<List<MediaSummary>> getTopRatedMovies({int page = 1});
  Future<List<MediaSummary>> getTopRatedSeries({int page = 1});
  Future<List<MediaSummary>> getNowPlayingMovies({int page = 1});
  Future<List<MediaSummary>> getOnTheAirSeries({int page = 1});
  Future<List<MediaSummary>> getRecommended(List<int> genreIds);
}

class TmdbMediaRepository implements MediaRepository {
  TmdbMediaRepository(this._remote);

  final TmdbRemoteDataSource _remote;

  @override
  Future<List<MediaSummary>> search(String query) => _remote.search(query);

  @override
  Future<List<MediaSummary>> advancedSearch(SearchParams params) =>
      _remote.advancedSearch(params);

  @override
  Future<MovieDetail> getMovieDetail(int id) => _remote.getMovieDetail(id);

  @override
  Future<SeriesDetail> getSeriesDetail(int id) => _remote.getSeriesDetail(id);

  @override
  Future<List<EpisodeDetail>> getSeasonEpisodes({
    required int seriesId,
    required int seasonNumber,
  }) =>
      _remote.getSeasonEpisodes(seriesId: seriesId, seasonNumber: seasonNumber);

  @override
  Future<List<MediaSummary>> getPopularMovies({int page = 1}) =>
      _remote.getPopularMovies(page: page);

  @override
  Future<List<MediaSummary>> getPopularSeries({int page = 1}) =>
      _remote.getPopularSeries(page: page);

  @override
  Future<List<MediaSummary>> getTopRatedMovies({int page = 1}) =>
      _remote.getTopRatedMovies(page: page);

  @override
  Future<List<MediaSummary>> getTopRatedSeries({int page = 1}) =>
      _remote.getTopRatedSeries(page: page);

  @override
  Future<List<MediaSummary>> getNowPlayingMovies({int page = 1}) =>
      _remote.getNowPlayingMovies(page: page);

  @override
  Future<List<MediaSummary>> getOnTheAirSeries({int page = 1}) =>
      _remote.getOnTheAirSeries(page: page);

  @override
  Future<List<MediaSummary>> getRecommended(List<int> genreIds) =>
      _remote.discoverByGenres(genreIds);
}
