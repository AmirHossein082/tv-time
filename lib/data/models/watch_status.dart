enum WatchStatus {
  planToWatch,
  watching,
  watched,
  paused,
  dropped,
  interested,
}

extension WatchStatusX on WatchStatus {
  String get label => switch (this) {
        WatchStatus.planToWatch => 'قصد تماشا دارم',
        WatchStatus.watching => 'در حال تماشا',
        WatchStatus.watched => 'تماشا شده',
        WatchStatus.paused => 'متوقف شده',
        WatchStatus.dropped => 'رها شده',
        WatchStatus.interested => 'مورد علاقه',
      };

  String get storageKey => name;
}

enum WatchlistCategory {
  watching,
  watched,
  planToWatch,
  interested,
}

extension WatchlistCategoryX on WatchlistCategory {
  String get label => switch (this) {
        WatchlistCategory.watching => 'در حال تماشا',
        WatchlistCategory.watched => 'تماشا شده',
        WatchlistCategory.planToWatch => 'بعداً تماشا می‌کنم',
        WatchlistCategory.interested => 'مورد علاقه‌ها',
      };
}
