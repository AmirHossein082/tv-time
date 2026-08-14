import 'package:hive_flutter/hive_flutter.dart';

class HiveBoxes {
  static const users = 'users';
  static const session = 'session';
  static const watchStatus = 'watch_status';
  static const watchedEpisodes = 'watched_episodes';
  static const ratings = 'ratings';
  static const reviews = 'reviews';
  static const customLists = 'custom_lists';
  static const watchlist = 'watchlist';
}

class HiveStorage {
  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<String>(HiveBoxes.users),
      Hive.openBox<String>(HiveBoxes.session),
      Hive.openBox<String>(HiveBoxes.watchStatus),
      Hive.openBox<String>(HiveBoxes.watchedEpisodes),
      Hive.openBox<String>(HiveBoxes.ratings),
      Hive.openBox<String>(HiveBoxes.reviews),
      Hive.openBox<String>(HiveBoxes.customLists),
      Hive.openBox<String>(HiveBoxes.watchlist),
    ]);
  }

  static Box<String> box(String name) => Hive.box<String>(name);
}
