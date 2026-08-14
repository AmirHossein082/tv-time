# TV Time

اپلیکیشن فارسی مدیریت فیلم و سریال — پروژه درس برنامه‌سازی موبایل.

کاربر می‌تواند آثار را جستجو و جزئیات ببیند، وضعیت تماشا ثبت کند، فهرست بسازد، امتیاز و نظر بگذارد، و با ایمیل/رمز (و در صورت تمایل بیومتریک) وارد حساب شود. داده‌های فیلم و سریال از TMDB می‌آید؛ حساب کاربری و فعالیت‌های شخصی روی دستگاه ذخیره می‌شود.

---

## فناوری‌ها و دلیل انتخاب

| پکیج | نقش |
|------|-----|
| **Flutter** | رابط مشترک Android / iOS |
| **flutter_riverpod** | مدیریت وضعیت و تزریق وابستگی |
| **go_router** | مسیرها، تب‌ها و هدایت بر اساس ورود/مهمان |
| **dio** | درخواست HTTP به TMDB |
| **hive / hive_flutter** | ذخیره‌سازی محلی کاربران، فهرست‌ها، امتیاز و پیشرفت |
| **shared_preferences** | نشست یک‌ماهه، پرچم بیومتریک، کد بازیابی رمز |
| **local_auth** | ورود با اثر انگشت / تشخیص چهره |
| **cached_network_image** | کش پوسترها |
| **flutter_localizations + intl** | فارسی و راست‌به‌چپ |
| **crypto** | هش رمز عبور با salt |
| **image_picker / path_provider** | انتخاب و ذخیره آواتار |
| **uuid / equatable** | شناسه یکتا و مقایسه مدل‌ها |

---

## معماری کلی

جریان داده از UI تا منبع داده این‌گونه است:

```
صفحه (features)
    ↓ watch / read
Provider (Riverpod)
    ↓
Repository
    ↓
DataSource (local Hive / remote TMDB)
```

- **لایه UI** (`lib/features` و `lib/shared`): فقط نمایش و رویداد کاربر.
- **لایه Provider** (`lib/providers`): وضعیت احراز هویت و دادهٔ رسانه‌ها را نگه می‌دارد.
- **لایه Repository**: API پایدار برای UI؛ منطق را به DataSource می‌سپارد.
- **لایه DataSource**: تماس واقعی با Hive/SharedPreferences یا TMDB.

احراز هویت و فعالیت کاربر **کاملاً محلی** است (بدون بک‌اند اختصاصی). تنها API خارجی، خواندن اطلاعات فیلم/سریال از TMDB است.

---

## ساختار پوشه‌ها

```
lib/
├── main.dart                 # نقطه ورود؛ SharedPreferences + Hive + ProviderScope
├── app/
│   ├── app.dart              # MaterialApp.router، locale فارسی، تم تاریک
│   └── router.dart           # تعریف مسیرها و redirect ورود/مهمان/بیومتریک
├── core/
│   ├── constants/            # ثابت‌های اپ و TMDB
│   ├── network/              # کلاینت HTTP و خطاهای شبکه
│   ├── theme/                # تم UI
│   └── utils/                # اعتبارسنجی، هش رمز، ارقام فارسی
├── data/
│   ├── models/               # مدل‌های داده
│   ├── datasources/
│   │   ├── local/            # Hive + SharedPreferences
│   │   └── remote/           # TMDB
│   └── repositories/         # لایه میانی
├── providers/                # Riverpod
├── features/                 # صفحات بر اساس قابلیت
│   ├── auth/
│   ├── home/
│   ├── search/
│   ├── movie/
│   ├── series/
│   ├── watchlist/
│   ├── lists/
│   ├── profile/
│   └── stats/
└── shared/widgets/           # ویجت‌های مشترک
```

---

## نقطه ورود و اپ

### `main.dart`
- `WidgetsFlutterBinding` را مقداردهی می‌کند.
- `SharedPreferences` را می‌سازد و `initializeApp` (باز کردن باکس‌های Hive) را صدا می‌زند.
- اپ را داخل `ProviderScope` با override کردن `sharedPreferencesProvider` اجرا می‌کند.

### `app/app.dart` — `TvTimeApp`
- `MaterialApp.router` با `locale: fa_IR`، تم تاریک و `routerConfig` از Riverpod.

### `app/router.dart` — `routerProvider` / `_RouterRefresh`
- مسیرهای اصلی (خانه، جستجو، فهرست، پروفایل) داخل `ShellRoute` با نوار پایین.
- مسیرهای جزئیات فیلم/سریال، احراز هویت، فهرست شخصی، آمار و ویرایش پروفایل بیرون از شل.
- مسیر ` /home/category/:category` برای صفحه «بیشتر» هر ردیف خانه.
- `redirect`:
  - کاربر لاگین‌شده از welcome/auth به خانه هدایت می‌شود.
  - بدون لاگین و بدون حالت مهمان → welcome.
  - اگر بیومتریک فعال باشد و نشست منتظر تأیید باشد → صفحه ورود.

---

## هسته (`lib/core`)

| فایل / کلاس | کار |
|-------------|-----|
| `AppConstants` | نام اپ، debounce جستجو، مدت نشست ۳۰ روز |
| `ApiConstants` | آدرس پایه TMDB، کلید API، توکن، آدرس تصویر |
| `ApiClient` | Dio با Bearer + `api_key` و `language=fa-IR`؛ فقط GET |
| `NetworkException` و زیرکلاس‌ها | نگاشت خطای شبکه به پیام فارسی |
| `AppTheme` | تم تاریک Material |
| `Validators` | اعتبارسنجی ایمیل، رمز و فیلدهای اجباری |
| `PasswordHasher` | `sha256(salt:password)` و تولید salt |
| `persian_digits.dart` | تبدیل رقم انگلیسی ↔ فارسی (`fa` / `en` / `faFixed`) |

---

## مدل‌ها (`lib/data/models`)

| کلاس / enum | کار |
|-------------|-----|
| `AppUser` | کاربر: نام، نام‌کاربری، ایمیل، هش/نمک رمز، آواتار، بیو |
| `MediaType` | فیلم یا سریال |
| `MediaSummary` | خلاصه اثر برای کارت‌ها و لیست‌ها |
| `MovieDetail` / `SeriesDetail` | جزئیات کامل فیلم/سریال از TMDB |
| `SeasonSummary` / `EpisodeDetail` | فصل و قسمت |
| `CastMember` / `Genre` | بازیگر و ژانر |
| `SearchMode` / `SearchParams` | حالت جستجو (عنوان، بازیگر، کارگردان، ژانر، سال) |
| `HomeCategory` | دسته‌های صفحه خانه |
| `WatchStatus` | وضعیت تماشا (قصد، در حال، دیده‌شده، متوقف، رها، علاقه) |
| `WatchlistCategory` | چهار فهرست ثابت: در حال تماشا، تماشا شده، بعداً، مورد علاقه‌ها |
| `UserMediaStatus` | وضعیت تماشای یک اثر برای یک کاربر |
| `WatchedEpisode` | قسمت علامت‌خورده به‌عنوان دیده‌شده |
| `UserRating` / `Review` | امتیاز ستاره‌ای و نظر متنی |
| `CustomList` / `CustomListItem` | فهرست شخصی و آیتم‌هایش |
| `UserStats` | آمار تجمیعی فعالیت |
| `SeriesProgressColor` / `SeriesProgressInfo` | رنگ و درصد پیشرفت تماشای سریال |

---

## منابع داده محلی (`lib/data/datasources/local`)

### `HiveStorage` / `HiveBoxes`
باکس‌های Hive از نوع `Box<String>` (JSON ذخیره‌شده):

| باکس | محتوا |
|------|--------|
| `users` | کاربران |
| `session` | شناسه کاربر جاری |
| `watch_status` | وضعیت تماشای آثار |
| `watched_episodes` | قسمت‌های دیده‌شده |
| `ratings` | امتیازها |
| `reviews` | نظرات |
| `custom_lists` | فهرست‌های شخصی |
| `watchlist` | چهار فهرست ثابت |

### `AuthLocalDataSource`
منطق واقعی احراز هویت:

- ثبت‌نام با بررسی ایمیل/نام‌کاربری تکراری
- ورود با مقایسه هش رمز
- نشست ۳۰ روزه در SharedPreferences (+ آینه در Hive)
- خروج امن (پاک کردن نشست و خاموش کردن بیومتریک)
- بازیابی رمز سه‌مرحله‌ای: درخواست کد ۶ رقمی → تأیید → تغییر رمز
- پرچم `biometric_enabled`

کلاس کمکی: `PasswordResetOtp`، `AuthException`.

### `UserDataLocalDataSource`
CRUD محلی برای وضعیت تماشا، قسمت‌های دیده‌شده، امتیاز، نظر، فهرست تماشا و فهرست شخصی.

---

## منبع داده راه دور (`lib/data/datasources/remote`)

### `TmdbRemoteDataSource`
فراخوانی endpointهای TMDB: جستجو، discover، محبوب/امتیازبالا/جدید، جزئیات فیلم/سریال، فصل‌ها و قسمت‌ها؛ تبدیل JSON به مدل‌های اپ.

---

## مخزن‌ها (`lib/data/repositories`)

| کلاس | کار |
|------|-----|
| `AuthRepository` | پوشش نازک روی `AuthLocalDataSource` برای UI/Provider |
| `MediaRepository` (abstract) + `TmdbMediaRepository` | قرارداد دسترسی به فیلم/سریال؛ پیاده‌سازی از طریق TMDB |
| `UserDataRepository` | دسترسی به داده‌های کاربر + محاسبه پیشرفت سریال و آمار |

منطق رنگ پیشرفت سریال در `calculateSeriesProgress`:

- **مشکی/خاکستری**: هنوز شروع نشده
- **زرد**: قسمت دیده‌نشده باقی مانده
- **سبز**: همه قسمت‌های فعلی دیده شده؛ سریال ادامه دارد
- **بنفش**: سریال تمام شده و کامل دیده شده
- **قرمز**: تماشا متوقف / رها شده

---

## Providerها (`lib/providers`)

### `providers.dart`
| Provider / کلاس | کار |
|-----------------|-----|
| `sharedPreferencesProvider` | نمونه SharedPreferences (در `main` override می‌شود) |
| `apiClientProvider` | Dio کلاینت |
| `tmdbRemoteDataSourceProvider` | منبع TMDB |
| `mediaRepositoryProvider` | مخزن رسانه |
| `authLocalDataSourceProvider` / `authRepositoryProvider` | احراز هویت |
| `userDataLocalDataSourceProvider` / `userDataRepositoryProvider` | داده کاربر |
| `authStateProvider` + `AuthNotifier` | وضعیت کاربر جاری (`AsyncValue<AppUser?>`) |

`AuthNotifier`: بارگذاری نشست، ورود، ثبت‌نام، خروج، به‌روزرسانی پروفایل، باز کردن نشست بعد از بیومتریک. اگر بیومتریک فعال باشد تا تأیید موفق، state روی `null` می‌ماند.

### `media_providers.dart`
| Provider | کار |
|----------|-----|
| `homeContentProvider` | شش ردیف صفحه خانه |
| `homeCategoryProvider` | صفحه‌بندی یک دسته برای «بیشتر» |
| `searchParamsProvider` / `searchResultsProvider` | پارامتر و نتیجه جستجو |
| `movieDetailProvider` / `seriesDetailProvider` | جزئیات اثر |
| `seasonEpisodesProvider` | قسمت‌های یک فصل |

### `guest_gate.dart` (و در صورت نیاز `auth_role_providers.dart`)
- `isGuestProvider` / `isMemberProvider`: نقش مهمان یا عضو
- `guestSessionProvider` (در `welcome_screen.dart`): آیا کاربر «ادامه به‌عنوان مهمان» را زده است

---

## صفحات (`lib/features`)

### احراز هویت — `features/auth`
| صفحه | کار |
|------|-----|
| `WelcomeScreen` | انتخاب مهمان / ورود / ثبت‌نام |
| `LoginScreen` | ورود ایمیل+رمز، چک‌باکس نشست یک‌ماهه و بیومتریک، تلاش خودکار بیومتریک |
| `RegisterScreen` | ثبت‌نام با فیلدهای پروفایل و آواتار اختیاری؛ خطا روی همان صفحه |
| `ForgotPasswordScreen` | سه مرحله: ایمیل → کد → رمز جدید |

### خانه — `features/home`
| صفحه / ویجت | کار |
|-------------|-----|
| `MainShell` | نوار پایین (خانه، جستجو، فهرست، پروفایل/ورود) + رفتار Back: از تب‌های دیگر به خانه، از خانه خروج از اپ |
| `HomeScreen` | ردیف‌های افقی با دکمه «بیشتر» |
| `HomeCategoryScreen` | شبکه آثار یک دسته + بارگذاری صفحه بعدی |

### جستجو — `features/search`
`SearchScreen`: حالت‌های عنوان/بازیگر/کارگردان/ژانر/سال با debounce؛ پشتیبانی رقم فارسی در سال.

### فیلم و سریال
| صفحه | کار |
|------|-----|
| `MovieDetailScreen` | جزئیات فیلم، وضعیت تماشا، افزودن به فهرست، امتیاز، نظر |
| `SeriesDetailScreen` | جزئیات سریال، نوار پیشرفت رنگی + راهنما، فصل‌ها، فهرست، امتیاز، نظر |
| `SeasonDetailScreen` | لیست قسمت‌های فصل و شمارش دیده‌شده |
| `EpisodeDetailScreen` | جزئیات قسمت و toggle مشاهده‌شده |

### فهرست‌ها
| صفحه | کار |
|------|-----|
| `WatchlistScreen` | چهار تب فهرست ثابت |
| `CustomListsScreen` | ساخت/حذف فهرست شخصی |
| `CustomListDetailScreen` | آیتم‌های یک فهرست + حذف از فهرست |

### پروفایل و آمار
| صفحه | کار |
|------|-----|
| `ProfileScreen` | اطلاعات عضو، میانبرها، خروج امن؛ برای مهمان دعوت به ورود |
| `EditProfileScreen` | ویرایش نام، ایمیل، نام‌کاربری، بیو، آواتار (با بررسی تکراری بودن) |
| `StatsScreen` | آمار فیلم/سریال/قسمت، زمان تقریبی، میانگین امتیاز |

---

## ویجت‌های مشترک (`lib/shared/widgets`)

| ویجت | کار |
|------|-----|
| `PosterImage` | پوستر شبکه با کش؛ نوار پیشرفت پایین پوستر |
| `MediaCard` / `MediaHorizontalList` | کارت اثر و ردیف افقی با «بیشتر» |
| `AddToListsSection` | تیتر «افزودن به فهرست»، چهار فهرست ثابت، فهرست‌های شخصی و ساخت فهرست جدید |
| `SeriesProgressBar` / `SeriesProgressLegend` | نوار درصد + راهنمای رنگ |
| `StarRating` / `StarDistribution` | امتیازدهی و توزیع درصد ستاره‌ها (ارقام فارسی) |
| `ReviewTile` | نمایش نظر با مخفی‌سازی اسپویلر |
| `AvatarCircle` / `AvatarPicker` | نمایش و انتخاب آواتار |
| `GuestModeBanner` / `MemberOnlyCard` / `GuestGatePage` | محدودیت دسترسی مهمان |
| `LoadingView` / `ErrorView` | حالت بارگذاری و خطا با دکمه تلاش دوباره |

---

## جریان‌های مهم کاربر

### ورود و نشست
1. ثبت‌نام یا ورود با ایمیل و رمز.
2. در صورت تیک «مرا به خاطر بسپار»، نشست تا ۳۰ روز نگه داشته می‌شود.
3. در صورت فعال‌سازی بیومتریک، دفعات بعد با اثر انگشت/چهره باز می‌شود (نشست تا تأیید قفل می‌ماند).
4. «خروج امن» نشست و بیومتریک را پاک می‌کند و به welcome می‌رود.

### بازیابی رمز
1. درخواست کد با ایمیل.
2. تأیید کد ۶ رقمی (۱۰ دقیقه اعتبار).
3. تعیین رمز جدید.

> نسخه فعلی محلی است و سرور ایمیل ندارد؛ کد آزمایشی در SnackBar نشان داده می‌شود.

### پیشرفت سریال
با علامت‌گذاری قسمت‌ها درصد محاسبه می‌شود و رنگ بر اساس وضعیت تماشا و وضعیت پخش سریال (ادامه‌دار / تمام‌شده) انتخاب می‌شود.

### Back سیستم
- در تب غیر از خانه → رفتن به خانه.
- در خانه → خروج از اپ.

---

## اجرا

1. Flutter SDK و یک شبیه‌ساز یا دستگاه آماده کنید.
2. وابستگی‌ها:

```bash
flutter pub get
```

3. اجرا:

```bash
flutter run
```

تنظیمات TMDB در `lib/core/constants/api_constants.dart` است.

### Android
`MainActivity` از `FlutterFragmentActivity` ارث می‌برد (نیاز `local_auth`). مجوزهای `INTERNET`، `USE_BIOMETRIC` و دوربین/گالری در Manifest هستند.

### iOS
در `Info.plist` کلیدهای Face ID، دوربین و گالری تعریف شده‌اند.

---

## نکات طراحی

- UI فارسی و RTL؛ اعداد قابل‌مشاهده با رقم فارسی.
- مهمان: جستجو و مشاهده جزئیات؛ عضو: ثبت فعالیت شخصی.
- داده‌های کاربری فقط روی همان دستگاه‌اند؛ نصب مجدد آن‌ها را پاک می‌کند.
- برای انتشار واقعی، ارسال کد بازیابی باید به بک‌اند امن و سرویس ایمیل منتقل شود.
