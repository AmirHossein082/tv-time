import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../models/media_type.dart';
import '../../models/user_data_models.dart';
import '../../models/watch_status.dart';
import 'hive_storage.dart';

class UserDataLocalDataSource {
  Box<String> get _watchStatusBox => HiveStorage.box(HiveBoxes.watchStatus);
  Box<String> get _watchedEpisodesBox => HiveStorage.box(HiveBoxes.watchedEpisodes);
  Box<String> get _ratingsBox => HiveStorage.box(HiveBoxes.ratings);
  Box<String> get _reviewsBox => HiveStorage.box(HiveBoxes.reviews);
  Box<String> get _customListsBox => HiveStorage.box(HiveBoxes.customLists);
  Box<String> get _watchlistBox => HiveStorage.box(HiveBoxes.watchlist);

  Future<void> setWatchStatus(UserMediaStatus status) async {
    final key = '${status.userId}_${status.key}';
    await _watchStatusBox.put(key, jsonEncode(status.toJson()));
  }

  Future<void> removeWatchStatus({
    required String userId,
    required int mediaId,
    required MediaType mediaType,
  }) async {
    final key = '${userId}_${mediaType.name}_$mediaId';
    await _watchStatusBox.delete(key);
  }

  UserMediaStatus? getWatchStatus({
    required String userId,
    required int mediaId,
    required MediaType mediaType,
  }) {
    final key = '${userId}_${mediaType.name}_$mediaId';
    final raw = _watchStatusBox.get(key);
    if (raw == null) return null;
    return UserMediaStatus.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  List<UserMediaStatus> getAllWatchStatuses(String userId) {
    return _watchStatusBox.values
        .map((raw) => UserMediaStatus.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .where((status) => status.userId == userId)
        .toList();
  }

  Future<void> toggleEpisodeWatched(WatchedEpisode episode) async {
    final key = '${episode.userId}_${episode.key}';
    if (_watchedEpisodesBox.containsKey(key)) {
      await _watchedEpisodesBox.delete(key);
    } else {
      await _watchedEpisodesBox.put(key, jsonEncode(episode.toJson()));
    }
  }

  bool isEpisodeWatched({
    required String userId,
    required int seriesId,
    required int seasonNumber,
    required int episodeNumber,
  }) {
    final key = '${userId}_${seriesId}_${seasonNumber}_$episodeNumber';
    return _watchedEpisodesBox.containsKey(key);
  }

  List<WatchedEpisode> getWatchedEpisodes(String userId, int seriesId) {
    return _watchedEpisodesBox.values
        .map((raw) => WatchedEpisode.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .where((episode) => episode.userId == userId && episode.seriesId == seriesId)
        .toList();
  }

  int countWatchedEpisodes(String userId) {
    return _watchedEpisodesBox.values
        .map((raw) => WatchedEpisode.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .where((episode) => episode.userId == userId)
        .length;
  }

  Future<void> setRating(UserRating rating) async {
    final key = '${rating.userId}_${rating.key}';
    await _ratingsBox.put(key, jsonEncode(rating.toJson()));
  }

  UserRating? getRating({
    required String userId,
    required int mediaId,
    required MediaType mediaType,
  }) {
    final key = '${userId}_${mediaType.name}_$mediaId';
    final raw = _ratingsBox.get(key);
    if (raw == null) return null;
    return UserRating.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  List<UserRating> getRatingsForMedia({
    required int mediaId,
    required MediaType mediaType,
  }) {
    return _ratingsBox.values
        .map((raw) => UserRating.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .where((rating) => rating.mediaId == mediaId && rating.mediaType == mediaType)
        .toList();
  }

  List<UserRating> getUserRatings(String userId) {
    return _ratingsBox.values
        .map((raw) => UserRating.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .where((rating) => rating.userId == userId)
        .toList();
  }

  Future<void> addReview(Review review) async {
    await _reviewsBox.put(review.id, jsonEncode(review.toJson()));
  }

  Future<void> updateReview(Review review) async {
    await _reviewsBox.put(review.id, jsonEncode(review.toJson()));
  }

  List<Review> getReviewsForMedia({
    required int mediaId,
    required MediaType mediaType,
  }) {
    return _reviewsBox.values
        .map((raw) => Review.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .where((review) => review.mediaId == mediaId && review.mediaType == mediaType)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<CustomList> createCustomList({
    required String userId,
    required String name,
  }) async {
    final list = CustomList(
      id: const Uuid().v4(),
      userId: userId,
      name: name,
    );
    await _customListsBox.put(list.id, jsonEncode(list.toJson()));
    return list;
  }

  Future<void> saveCustomList(CustomList list) async {
    await _customListsBox.put(list.id, jsonEncode(list.toJson()));
  }

  Future<void> deleteCustomList(String listId) async {
    await _customListsBox.delete(listId);
  }

  Future<void> renameCustomList({
    required String listId,
    required String name,
  }) async {
    final list = _getCustomListById(listId);
    if (list == null) return;
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await saveCustomList(list.copyWith(name: trimmed));
  }

  Future<void> addToCustomList({
    required String listId,
    required CustomListItem item,
  }) async {
    final list = _getCustomListById(listId);
    if (list == null) return;
    if (list.items.any((existing) => existing.key == item.key)) return;
    await saveCustomList(
      list.copyWith(items: [...list.items, item]),
    );
  }

  Future<void> removeFromCustomList({
    required String listId,
    required int mediaId,
    required MediaType mediaType,
  }) async {
    final list = _getCustomListById(listId);
    if (list == null) return;
    await saveCustomList(
      list.copyWith(
        items: list.items
            .where(
              (existing) =>
                  !(existing.mediaId == mediaId &&
                      existing.mediaType == mediaType),
            )
            .toList(),
      ),
    );
  }

  bool isInCustomList({
    required String listId,
    required int mediaId,
    required MediaType mediaType,
  }) {
    final list = _getCustomListById(listId);
    if (list == null) return false;
    return list.items.any(
      (item) => item.mediaId == mediaId && item.mediaType == mediaType,
    );
  }

  CustomList? _getCustomListById(String listId) {
    final raw = _customListsBox.get(listId);
    if (raw == null) return null;
    return CustomList.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  List<CustomList> getCustomLists(String userId) {
    return _customListsBox.values
        .map((raw) => CustomList.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .where((list) => list.userId == userId)
        .toList();
  }

  Future<void> addToWatchlist({
    required String userId,
    required CustomListItem item,
    required WatchlistCategory category,
  }) async {
    final key = '${userId}_${category.name}_${item.key}';
    await _watchlistBox.put(
      key,
      jsonEncode({
        'userId': userId,
        'category': category.name,
        ...item.toJson(),
      }),
    );
  }

  Future<void> removeFromWatchlist({
    required String userId,
    required int mediaId,
    required MediaType mediaType,
    required WatchlistCategory category,
  }) async {
    final key = '${userId}_${category.name}_${mediaType.name}_$mediaId';
    await _watchlistBox.delete(key);
  }

  bool isInWatchlist({
    required String userId,
    required int mediaId,
    required MediaType mediaType,
    required WatchlistCategory category,
  }) {
    final key = '${userId}_${category.name}_${mediaType.name}_$mediaId';
    return _watchlistBox.containsKey(key);
  }

  List<CustomListItem> getWatchlistItems({
    required String userId,
    required WatchlistCategory category,
  }) {
    return _watchlistBox.values
        .map((raw) => jsonDecode(raw) as Map<String, dynamic>)
        .where((item) => item['userId'] == userId && item['category'] == category.name)
        .map(
          (item) => CustomListItem(
            mediaId: item['mediaId'] as int,
            mediaType: MediaType.values.byName(item['mediaType'] as String),
            title: item['title'] as String,
            posterPath: item['posterPath'] as String?,
          ),
        )
        .toList();
  }
}
