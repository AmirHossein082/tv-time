import '../../../core/network/api_client.dart';
import '../../models/media_models.dart';
import '../../models/search_params.dart';

class TmdbRemoteDataSource {
  TmdbRemoteDataSource(this._client);

  final ApiClient _client;

  Future<List<MediaSummary>> search(String query) async {
    return advancedSearch(SearchParams(query: query, mode: SearchMode.title));
  }

  Future<List<MediaSummary>> advancedSearch(SearchParams params) async {
    switch (params.mode) {
      case SearchMode.title:
        return _searchByTitle(params.query);
      case SearchMode.actor:
        return _searchByPerson(params.query, department: 'Acting');
      case SearchMode.director:
        return _searchByPerson(params.query, job: 'Director');
      case SearchMode.genre:
        if (params.genreId == null) return [];
        return _discover(genreId: params.genreId, year: params.year);
      case SearchMode.year:
        final year = params.year ?? int.tryParse(params.query.trim());
        if (year == null) return [];
        return _discover(year: year);
    }
  }

  Future<List<MediaSummary>> _searchByTitle(String query) async {
    if (query.trim().length < 2) return [];

    // جست‌وجوی همزمان فیلم و سریال (پایدارتر از multi در بعضی پاسخ‌ها)
    final responses = await Future.wait([
      _client.get<Map<String, dynamic>>(
        '/search/movie',
        queryParameters: {
          'query': query.trim(),
          'include_adult': false,
        },
      ),
      _client.get<Map<String, dynamic>>(
        '/search/tv',
        queryParameters: {
          'query': query.trim(),
          'include_adult': false,
        },
      ),
    ]);

    final movies = (responses[0].data?['results'] as List<dynamic>? ?? [])
        .map((item) => MediaSummary.fromMovieJson(item as Map<String, dynamic>));
    final series = (responses[1].data?['results'] as List<dynamic>? ?? [])
        .map((item) => MediaSummary.fromSeriesJson(item as Map<String, dynamic>));

    final merged = [...movies, ...series];
    merged.sort(
      (a, b) => (b.voteAverage ?? 0).compareTo(a.voteAverage ?? 0),
    );
    return merged;
  }

  Future<List<MediaSummary>> _searchByPerson(
    String query, {
    String? department,
    String? job,
  }) async {
    if (query.trim().length < 2) return [];
    final personResponse = await _client.get<Map<String, dynamic>>(
      '/search/person',
      queryParameters: {'query': query, 'include_adult': false},
    );
    final people = personResponse.data?['results'] as List<dynamic>? ?? [];
    if (people.isEmpty) return [];

    final personId = (people.first as Map<String, dynamic>)['id'] as int;
    final creditsResponse = await _client.get<Map<String, dynamic>>(
      '/person/$personId/combined_credits',
    );

    final cast = creditsResponse.data?['cast'] as List<dynamic>? ?? [];
    final crew = creditsResponse.data?['crew'] as List<dynamic>? ?? [];

    Iterable<Map<String, dynamic>> items;
    if (job != null) {
      items = crew
          .map((e) => e as Map<String, dynamic>)
          .where((e) => e['job'] == job);
    } else if (department != null) {
      items = cast
          .map((e) => e as Map<String, dynamic>)
          .where(
            (e) =>
                (e['media_type'] == 'movie' || e['media_type'] == 'tv') &&
                (e['known_for_department'] == null ||
                    e['character'] != null),
          );
    } else {
      items = [...cast, ...crew].map((e) => e as Map<String, dynamic>);
    }

    final seen = <String>{};
    final results = <MediaSummary>[];
    for (final item in items) {
      final mediaType = item['media_type'] as String?;
      if (mediaType != 'movie' && mediaType != 'tv') continue;
      final id = item['id'] as int?;
      if (id == null) continue;
      final key = '${mediaType}_$id';
      if (!seen.add(key)) continue;
      results.add(MediaSummary.fromSearchJson(item));
      if (results.length >= 40) break;
    }
    return results;
  }

  Future<List<MediaSummary>> _discover({int? genreId, int? year}) async {
    final movieParams = <String, dynamic>{
      'sort_by': 'popularity.desc',
      if (genreId != null) 'with_genres': genreId,
      if (year != null) 'primary_release_year': year,
    };
    final tvParams = <String, dynamic>{
      'sort_by': 'popularity.desc',
      if (genreId != null) 'with_genres': genreId,
      if (year != null) 'first_air_date_year': year,
    };

    final responses = await Future.wait([
      _client.get<Map<String, dynamic>>(
        '/discover/movie',
        queryParameters: movieParams,
      ),
      _client.get<Map<String, dynamic>>(
        '/discover/tv',
        queryParameters: tvParams,
      ),
    ]);

    final movies = (responses[0].data?['results'] as List<dynamic>? ?? [])
        .map((e) => MediaSummary.fromMovieJson(e as Map<String, dynamic>));
    final series = (responses[1].data?['results'] as List<dynamic>? ?? [])
        .map((e) => MediaSummary.fromSeriesJson(e as Map<String, dynamic>));
    return [...movies, ...series];
  }

  Future<MovieDetail> getMovieDetail(int id) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/movie/$id',
      queryParameters: {'append_to_response': 'credits'},
    );
    return MovieDetail.fromJson(response.data!);
  }

  Future<SeriesDetail> getSeriesDetail(int id) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/tv/$id',
      queryParameters: {'append_to_response': 'credits'},
    );
    return SeriesDetail.fromJson(response.data!);
  }

  Future<List<EpisodeDetail>> getSeasonEpisodes({
    required int seriesId,
    required int seasonNumber,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/tv/$seriesId/season/$seasonNumber',
    );
    final episodes = response.data?['episodes'] as List<dynamic>? ?? [];
    return episodes
        .map((item) => EpisodeDetail.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MediaSummary>> getPopularMovies({int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/movie/popular',
      queryParameters: {'page': page},
    );
    final results = response.data?['results'] as List<dynamic>? ?? [];
    return results
        .map((item) => MediaSummary.fromMovieJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MediaSummary>> getPopularSeries({int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/tv/popular',
      queryParameters: {'page': page},
    );
    final results = response.data?['results'] as List<dynamic>? ?? [];
    return results
        .map((item) => MediaSummary.fromSeriesJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MediaSummary>> getTopRatedMovies({int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/movie/top_rated',
      queryParameters: {'page': page},
    );
    final results = response.data?['results'] as List<dynamic>? ?? [];
    return results
        .map((item) => MediaSummary.fromMovieJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MediaSummary>> getTopRatedSeries({int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/tv/top_rated',
      queryParameters: {'page': page},
    );
    final results = response.data?['results'] as List<dynamic>? ?? [];
    return results
        .map((item) => MediaSummary.fromSeriesJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MediaSummary>> getNowPlayingMovies({int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/movie/now_playing',
      queryParameters: {'page': page},
    );
    final results = response.data?['results'] as List<dynamic>? ?? [];
    return results
        .map((item) => MediaSummary.fromMovieJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MediaSummary>> getOnTheAirSeries({int page = 1}) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/tv/on_the_air',
      queryParameters: {'page': page},
    );
    final results = response.data?['results'] as List<dynamic>? ?? [];
    return results
        .map((item) => MediaSummary.fromSeriesJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MediaSummary>> discoverByGenres(List<int> genreIds) async {
    if (genreIds.isEmpty) return getPopularMovies();
    final response = await _client.get<Map<String, dynamic>>(
      '/discover/movie',
      queryParameters: {
        'with_genres': genreIds.join(','),
        'sort_by': 'popularity.desc',
      },
    );
    final results = response.data?['results'] as List<dynamic>? ?? [];
    return results
        .map((item) => MediaSummary.fromMovieJson(item as Map<String, dynamic>))
        .toList();
  }
}
