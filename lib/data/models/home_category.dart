enum HomeCategory {
  popularMovies,
  popularSeries,
  newMovies,
  topRatedMovies,
  topRatedSeries,
  onTheAirSeries,
}

extension HomeCategoryX on HomeCategory {
  String get label => switch (this) {
        HomeCategory.popularMovies => 'فیلم‌های محبوب',
        HomeCategory.popularSeries => 'سریال‌های محبوب',
        HomeCategory.newMovies => 'آثار جدید',
        HomeCategory.topRatedMovies => 'فیلم‌های دارای امتیاز بالا',
        HomeCategory.topRatedSeries => 'سریال‌های دارای امتیاز بالا',
        HomeCategory.onTheAirSeries => 'پیشنهادی',
      };

  String get path => name;
}
