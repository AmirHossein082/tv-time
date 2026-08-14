import '../datasources/local/user_data_local_datasource.dart';
import '../models/media_type.dart';
import '../models/user_data_models.dart';
import '../models/watch_status.dart';

class UserDataRepository {
  UserDataRepository(this._local);

  final UserDataLocalDataSource _local;

  Future<void> setWatchStatus(UserMediaStatus status) =>
      _local.setWatchStatus(status);

  Future<void> removeWatchStatus({
    required String userId,
    required int mediaId,
    required MediaType mediaType,
  }) =>
      _local.removeWatchStatus(
        userId: userId,
        mediaId: mediaId,
        mediaType: mediaType,
      );

  UserMediaStatus? getWatchStatus({
    required String userId,
    required int mediaId,
    required MediaType mediaType,
  }) =>
      _local.getWatchStatus(
        userId: userId,
        mediaId: mediaId,
        mediaType: mediaType,
      );

  List<UserMediaStatus> getAllWatchStatuses(String userId) =>
      _local.getAllWatchStatuses(userId);

  Future<void> toggleEpisodeWatched(WatchedEpisode episode) =>
      _local.toggleEpisodeWatched(episode);

  bool isEpisodeWatched({
    required String userId,
    required int seriesId,
    required int seasonNumber,
    required int episodeNumber,
  }) =>
      _local.isEpisodeWatched(
        userId: userId,
        seriesId: seriesId,
        seasonNumber: seasonNumber,
        episodeNumber: episodeNumber,
      );

  List<WatchedEpisode> getWatchedEpisodes(String userId, int seriesId) =>
      _local.getWatchedEpisodes(userId, seriesId);

  Future<void> setRating(UserRating rating) => _local.setRating(rating);

  UserRating? getRating({
    required String userId,
    required int mediaId,
    required MediaType mediaType,
  }) =>
      _local.getRating(userId: userId, mediaId: mediaId, mediaType: mediaType);

  List<UserRating> getUserRatings(String userId) =>
      _local.getUserRatings(userId);

  List<UserRating> getRatingsForMedia({
    required int mediaId,
    required MediaType mediaType,
  }) =>
      _local.getRatingsForMedia(mediaId: mediaId, mediaType: mediaType);

  Map<int, int> getStarDistribution({
    required int mediaId,
    required MediaType mediaType,
  }) {
    final ratings = getRatingsForMedia(mediaId: mediaId, mediaType: mediaType);
    final distribution = {for (var i = 1; i <= 5; i++) i: 0};
    for (final rating in ratings) {
      distribution[rating.stars] = (distribution[rating.stars] ?? 0) + 1;
    }
    return distribution;
  }

  Map<int, double> getStarPercentages({
    required int mediaId,
    required MediaType mediaType,
  }) {
    final distribution = getStarDistribution(
      mediaId: mediaId,
      mediaType: mediaType,
    );
    final total = distribution.values.fold<int>(0, (sum, count) => sum + count);
    if (total == 0) {
      return {for (var i = 1; i <= 5; i++) i: 0};
    }
    return {
      for (final entry in distribution.entries)
        entry.key: (entry.value / total) * 100,
    };
  }

  Future<void> addReview(Review review) => _local.addReview(review);

  Future<void> updateReview(Review review) => _local.updateReview(review);

  List<Review> getReviewsForMedia({
    required int mediaId,
    required MediaType mediaType,
  }) =>
      _local.getReviewsForMedia(mediaId: mediaId, mediaType: mediaType);

  Future<CustomList> createCustomList({
    required String userId,
    required String name,
  }) =>
      _local.createCustomList(userId: userId, name: name);

  Future<void> saveCustomList(CustomList list) => _local.saveCustomList(list);

  Future<void> deleteCustomList(String listId) => _local.deleteCustomList(listId);

  Future<void> renameCustomList({
    required String listId,
    required String name,
  }) =>
      _local.renameCustomList(listId: listId, name: name);

  Future<void> addToCustomList({
    required String listId,
    required CustomListItem item,
  }) =>
      _local.addToCustomList(listId: listId, item: item);

  Future<void> removeFromCustomList({
    required String listId,
    required int mediaId,
    required MediaType mediaType,
  }) =>
      _local.removeFromCustomList(
        listId: listId,
        mediaId: mediaId,
        mediaType: mediaType,
      );

  bool isInCustomList({
    required String listId,
    required int mediaId,
    required MediaType mediaType,
  }) =>
      _local.isInCustomList(
        listId: listId,
        mediaId: mediaId,
        mediaType: mediaType,
      );

  List<CustomList> getCustomLists(String userId) =>
      _local.getCustomLists(userId);

  Future<void> addToWatchlist({
    required String userId,
    required CustomListItem item,
    required WatchlistCategory category,
  }) =>
      _local.addToWatchlist(userId: userId, item: item, category: category);

  Future<void> removeFromWatchlist({
    required String userId,
    required int mediaId,
    required MediaType mediaType,
    required WatchlistCategory category,
  }) =>
      _local.removeFromWatchlist(
        userId: userId,
        mediaId: mediaId,
        mediaType: mediaType,
        category: category,
      );

  bool isInWatchlist({
    required String userId,
    required int mediaId,
    required MediaType mediaType,
    required WatchlistCategory category,
  }) =>
      _local.isInWatchlist(
        userId: userId,
        mediaId: mediaId,
        mediaType: mediaType,
        category: category,
      );

  List<CustomListItem> getWatchlistItems({
    required String userId,
    required WatchlistCategory category,
  }) =>
      _local.getWatchlistItems(userId: userId, category: category);

  SeriesProgressInfo calculateSeriesProgress({
    required String userId,
    required int seriesId,
    required int totalEpisodes,
    WatchStatus? status,
    String? seriesStatus,
  }) {
    final watched = _local.getWatchedEpisodes(userId, seriesId).length;
    final percent = totalEpisodes == 0 ? 0.0 : (watched / totalEpisodes) * 100;
    final isEnded = _isSeriesEnded(seriesStatus);

    SeriesProgressColor color;
    if (status == WatchStatus.dropped || status == WatchStatus.paused) {
      color = SeriesProgressColor.red;
    } else if (watched == 0) {
      color = SeriesProgressColor.grey;
    } else if (watched < totalEpisodes) {
      color = SeriesProgressColor.yellow;
    } else if (isEnded) {
      color = SeriesProgressColor.purple;
    } else {
      color = SeriesProgressColor.green;
    }

    return SeriesProgressInfo(
      percent: percent,
      watchedCount: watched,
      totalCount: totalEpisodes,
      color: color,
    );
  }

  bool _isSeriesEnded(String? status) {
    if (status == null || status.trim().isEmpty) return false;
    final normalized = status.trim().toLowerCase();
    return normalized == 'ended' ||
        normalized == 'canceled' ||
        normalized == 'cancelled' ||
        normalized.contains('ended') ||
        normalized.contains('cancel');
  }

  UserStats calculateStats({
    required String userId,
    required List<UserMediaStatus> statuses,
    required List<UserRating> ratings,
  }) {
    final watchedMovies = statuses
        .where(
          (status) =>
              status.mediaType == MediaType.movie &&
              status.status == WatchStatus.watched,
        )
        .length;
    final watchedSeries = statuses
        .where(
          (status) =>
              status.mediaType == MediaType.series &&
              status.status == WatchStatus.watched,
        )
        .length;
    final watchedEpisodes = _local.countWatchedEpisodes(userId);
    final averageRating = ratings.isEmpty
        ? 0.0
        : ratings.map((rating) => rating.stars).reduce((a, b) => a + b) /
            ratings.length;

    return UserStats(
      watchedMovies: watchedMovies,
      watchedSeries: watchedSeries,
      watchedEpisodes: watchedEpisodes,
      estimatedWatchMinutes: watchedEpisodes * 45,
      favoriteGenre: 'نامشخص',
      averageRating: averageRating,
    );
  }
}
