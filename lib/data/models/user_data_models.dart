import 'package:equatable/equatable.dart';

import 'media_type.dart';
import 'watch_status.dart';

class UserMediaStatus extends Equatable {
  const UserMediaStatus({
    required this.userId,
    required this.mediaId,
    required this.mediaType,
    required this.status,
    this.updatedAt,
  });

  final String userId;
  final int mediaId;
  final MediaType mediaType;
  final WatchStatus status;
  final DateTime? updatedAt;

  String get key => '${mediaType.name}_$mediaId';

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'mediaId': mediaId,
        'mediaType': mediaType.name,
        'status': status.name,
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory UserMediaStatus.fromJson(Map<String, dynamic> json) {
    return UserMediaStatus(
      userId: json['userId'] as String,
      mediaId: json['mediaId'] as int,
      mediaType: MediaType.values.byName(json['mediaType'] as String),
      status: WatchStatus.values.byName(json['status'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [userId, mediaId, mediaType];
}

class WatchedEpisode extends Equatable {
  const WatchedEpisode({
    required this.userId,
    required this.seriesId,
    required this.seasonNumber,
    required this.episodeNumber,
    this.watchedAt,
  });

  final String userId;
  final int seriesId;
  final int seasonNumber;
  final int episodeNumber;
  final DateTime? watchedAt;

  String get key => '${seriesId}_${seasonNumber}_$episodeNumber';

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'seriesId': seriesId,
        'seasonNumber': seasonNumber,
        'episodeNumber': episodeNumber,
        'watchedAt': watchedAt?.toIso8601String(),
      };

  factory WatchedEpisode.fromJson(Map<String, dynamic> json) {
    return WatchedEpisode(
      userId: json['userId'] as String,
      seriesId: json['seriesId'] as int,
      seasonNumber: json['seasonNumber'] as int,
      episodeNumber: json['episodeNumber'] as int,
      watchedAt: json['watchedAt'] != null
          ? DateTime.parse(json['watchedAt'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [userId, seriesId, seasonNumber, episodeNumber];
}

class UserRating extends Equatable {
  const UserRating({
    required this.userId,
    required this.mediaId,
    required this.mediaType,
    required this.stars,
    this.updatedAt,
  });

  final String userId;
  final int mediaId;
  final MediaType mediaType;
  final int stars;
  final DateTime? updatedAt;

  String get key => '${mediaType.name}_$mediaId';

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'mediaId': mediaId,
        'mediaType': mediaType.name,
        'stars': stars,
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory UserRating.fromJson(Map<String, dynamic> json) {
    return UserRating(
      userId: json['userId'] as String,
      mediaId: json['mediaId'] as int,
      mediaType: MediaType.values.byName(json['mediaType'] as String),
      stars: json['stars'] as int,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [userId, mediaId, mediaType];
}

class Review extends Equatable {
  const Review({
    required this.id,
    required this.userId,
    required this.username,
    required this.mediaId,
    required this.mediaType,
    required this.content,
    required this.createdAt,
    this.avatarPath,
    this.isSpoiler = false,
  });

  final String id;
  final String userId;
  final String username;
  final int mediaId;
  final MediaType mediaType;
  final String content;
  final DateTime createdAt;
  final String? avatarPath;
  final bool isSpoiler;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'username': username,
        'mediaId': mediaId,
        'mediaType': mediaType.name,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
        'avatarPath': avatarPath,
        'isSpoiler': isSpoiler,
      };

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      userId: json['userId'] as String,
      username: json['username'] as String,
      mediaId: json['mediaId'] as int,
      mediaType: MediaType.values.byName(json['mediaType'] as String),
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      avatarPath: json['avatarPath'] as String?,
      isSpoiler: json['isSpoiler'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [id];
}

class CustomList extends Equatable {
  const CustomList({
    required this.id,
    required this.userId,
    required this.name,
    this.items = const [],
  });

  final String id;
  final String userId;
  final String name;
  final List<CustomListItem> items;

  CustomList copyWith({String? name, List<CustomListItem>? items}) {
    return CustomList(
      id: id,
      userId: userId,
      name: name ?? this.name,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'name': name,
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory CustomList.fromJson(Map<String, dynamic> json) {
    return CustomList(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => CustomListItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  @override
  List<Object?> get props => [id];
}

class CustomListItem extends Equatable {
  const CustomListItem({
    required this.mediaId,
    required this.mediaType,
    required this.title,
    this.posterPath,
  });

  final int mediaId;
  final MediaType mediaType;
  final String title;
  final String? posterPath;

  String get key => '${mediaType.name}_$mediaId';

  Map<String, dynamic> toJson() => {
        'mediaId': mediaId,
        'mediaType': mediaType.name,
        'title': title,
        'posterPath': posterPath,
      };

  factory CustomListItem.fromJson(Map<String, dynamic> json) {
    return CustomListItem(
      mediaId: json['mediaId'] as int,
      mediaType: MediaType.values.byName(json['mediaType'] as String),
      title: json['title'] as String,
      posterPath: json['posterPath'] as String?,
    );
  }

  @override
  List<Object?> get props => [mediaId, mediaType];
}

class UserStats extends Equatable {
  const UserStats({
    required this.watchedMovies,
    required this.watchedSeries,
    required this.watchedEpisodes,
    required this.estimatedWatchMinutes,
    required this.favoriteGenre,
    required this.averageRating,
  });

  final int watchedMovies;
  final int watchedSeries;
  final int watchedEpisodes;
  final int estimatedWatchMinutes;
  final String favoriteGenre;
  final double averageRating;

  @override
  List<Object?> get props => [
        watchedMovies,
        watchedSeries,
        watchedEpisodes,
        estimatedWatchMinutes,
        favoriteGenre,
        averageRating,
      ];
}

enum SeriesProgressColor {
  grey,
  green,
  purple,
  red,
  yellow,
}

extension SeriesProgressColorX on SeriesProgressColor {
  String get label => switch (this) {
        SeriesProgressColor.grey => 'هنوز شروع نشده',
        SeriesProgressColor.yellow => 'قسمت دیده‌نشده باقی مانده',
        SeriesProgressColor.green => 'همه قسمت‌های فعلی دیده شده؛ سریال ادامه دارد',
        SeriesProgressColor.purple => 'سریال تمام شده و کامل دیده شده',
        SeriesProgressColor.red => 'تماشا متوقف شده',
      };
}

class SeriesProgressInfo {
  const SeriesProgressInfo({
    required this.percent,
    required this.watchedCount,
    required this.totalCount,
    required this.color,
  });

  final double percent;
  final int watchedCount;
  final int totalCount;
  final SeriesProgressColor color;

  String get colorLabel => color.label;
}
