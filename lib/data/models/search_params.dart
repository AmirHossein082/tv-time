enum SearchMode {
  title,
  actor,
  director,
  genre,
  year,
}

extension SearchModeX on SearchMode {
  String get label => switch (this) {
        SearchMode.title => 'نام اثر',
        SearchMode.actor => 'نام بازیگر',
        SearchMode.director => 'نام کارگردان',
        SearchMode.genre => 'ژانر',
        SearchMode.year => 'سال انتشار',
      };
}

class SearchParams {
  const SearchParams({
    this.query = '',
    this.mode = SearchMode.title,
    this.genreId,
    this.year,
  });

  final String query;
  final SearchMode mode;
  final int? genreId;
  final int? year;

  SearchParams copyWith({
    String? query,
    SearchMode? mode,
    int? genreId,
    int? year,
    bool clearGenre = false,
    bool clearYear = false,
  }) {
    return SearchParams(
      query: query ?? this.query,
      mode: mode ?? this.mode,
      genreId: clearGenre ? null : (genreId ?? this.genreId),
      year: clearYear ? null : (year ?? this.year),
    );
  }
}

/// ژانرهای رایج TMDB (فیلم)
const tmdbGenres = <({int id, String name})>[
  (id: 28, name: 'اکشن'),
  (id: 12, name: 'ماجراجویی'),
  (id: 16, name: 'انیمیشن'),
  (id: 35, name: 'کمدی'),
  (id: 80, name: 'جنایی'),
  (id: 99, name: 'مستند'),
  (id: 18, name: 'درام'),
  (id: 10751, name: 'خانوادگی'),
  (id: 14, name: 'فانتزی'),
  (id: 36, name: 'تاریخی'),
  (id: 27, name: 'ترسناک'),
  (id: 10402, name: 'موسیقی'),
  (id: 9648, name: 'رازآلود'),
  (id: 10749, name: 'عاشقانه'),
  (id: 878, name: 'علمی‌تخیلی'),
  (id: 53, name: 'هیجان‌انگیز'),
  (id: 10752, name: 'جنگی'),
  (id: 37, name: 'وسترن'),
];
