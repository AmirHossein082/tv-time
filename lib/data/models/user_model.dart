import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
    this.avatarPath,
    this.bio,
    this.watchedMoviesCount = 0,
    this.followedSeriesCount = 0,
    this.interestList = const [],
  });

  final String id;
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String passwordHash;
  final String passwordSalt;
  final String? avatarPath;
  final String? bio;
  final int watchedMoviesCount;
  final int followedSeriesCount;
  final List<String> interestList;

  String get fullName => '$firstName $lastName';

  AppUser copyWith({
    String? firstName,
    String? lastName,
    String? username,
    String? email,
    String? passwordHash,
    String? passwordSalt,
    String? avatarPath,
    bool clearAvatar = false,
    String? bio,
    int? watchedMoviesCount,
    int? followedSeriesCount,
    List<String>? interestList,
  }) {
    return AppUser(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      username: username ?? this.username,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
      bio: bio ?? this.bio,
      watchedMoviesCount: watchedMoviesCount ?? this.watchedMoviesCount,
      followedSeriesCount: followedSeriesCount ?? this.followedSeriesCount,
      interestList: interestList ?? this.interestList,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'lastName': lastName,
        'username': username,
        'email': email,
        'passwordHash': passwordHash,
        'passwordSalt': passwordSalt,
        'avatarPath': avatarPath,
        'bio': bio,
        'watchedMoviesCount': watchedMoviesCount,
        'followedSeriesCount': followedSeriesCount,
        'interestList': interestList,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      passwordHash: json['passwordHash'] as String,
      passwordSalt: json['passwordSalt'] as String,
      avatarPath: json['avatarPath'] as String?,
      bio: json['bio'] as String?,
      watchedMoviesCount: json['watchedMoviesCount'] as int? ?? 0,
      followedSeriesCount: json['followedSeriesCount'] as int? ?? 0,
      interestList: (json['interestList'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );
  }

  @override
  List<Object?> get props => [id];
}
