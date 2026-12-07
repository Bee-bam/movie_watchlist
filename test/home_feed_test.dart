import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:movie_watchlist/core/config/api_config.dart';
import 'package:movie_watchlist/features/auth/domain/app_user.dart';
import 'package:movie_watchlist/features/auth/providers/auth_provider.dart';
import 'package:movie_watchlist/features/auth/providers/auth_state.dart';
import 'package:movie_watchlist/features/watchlist/data/media_api_service.dart';
import 'package:movie_watchlist/features/watchlist/data/watchlist_respository.dart';
import 'package:movie_watchlist/features/watchlist/domain/media_item.dart';
import 'package:movie_watchlist/features/watchlist/domain/watchlist_item.dart';
import 'package:movie_watchlist/features/watchlist/presentation/screens/category_media_screen.dart';
import 'package:movie_watchlist/features/watchlist/presentation/screens/home_tab_screen.dart';
import 'package:movie_watchlist/features/watchlist/presentation/widgets/trending_hero_banner.dart';
import 'package:movie_watchlist/features/watchlist/providers/media_api_provider.dart';
import 'package:movie_watchlist/features/watchlist/providers/watchlist_repository_provider.dart';

class _FakeAuthNotifier extends AuthNotifier {
  @override
  AuthState build() {
    return const AuthState(
      user: AppUser(id: 1, username: 'Alex', email: 'alex@example.com'),
    );
  }
}

class _FakeWatchlistRepository extends WatchlistRepository {
  final List<WatchlistItem> _items = [];
  int _nextId = 1;

  @override
  Future<List<WatchlistItem>> getWatchlist(int userId) async {
    return _items.where((item) => item.userId == userId).toList();
  }

  @override
  Future<bool> isInWatchlist({
    required int userId,
    required int mediaId,
    required String mediaType,
  }) async {
    return _items.any(
      (item) =>
          item.userId == userId &&
          item.mediaId == mediaId &&
          item.mediaType == mediaType,
    );
  }

  @override
  Future<void> addToWatchlist({
    required int userId,
    required int mediaId,
    required String mediaType,
    required String title,
    String? posterPath,
    double? rating,
    String? year,
  }) async {
    _items.add(
      WatchlistItem(
        id: _nextId++,
        userId: userId,
        mediaId: mediaId,
        mediaType: mediaType,
        title: title,
        posterPath: posterPath,
        rating: rating,
        year: year,
        isWatched: false,
      ),
    );
  }

  @override
  Future<void> removeFromWatchlist(int id) async {
    _items.removeWhere((item) => item.id == id);
  }
}

class _DummyHttpClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    throw UnimplementedError();
  }
}

class _FakeMediaApiService extends MediaApiService {
  _FakeMediaApiService() : super(client: _DummyHttpClient());

  static MediaItem _item(int id, String title, String mediaType) {
    return MediaItem(
      id: id,
      title: title,
      mediaType: mediaType,
      rating: 8.5,
      year: '2025',
      overview: 'Overview for $title',
    );
  }

  @override
  Future<List<MediaItem>> fetchTrending({int page = 1}) async {
    return [
      _item(101, 'Trending Hero One', 'movie'),
      _item(102, 'Trending Hero Two', 'tv'),
    ];
  }

  @override
  Future<List<MediaItem>> fetchPopularMovies({int page = 1}) async {
    return [_item(201, 'Popular Movie A', 'movie')];
  }

  @override
  Future<List<MediaItem>> fetchTopRatedMovies({int page = 1}) async {
    return [_item(301, 'Top Rated Movie A', 'movie')];
  }

  @override
  Future<List<MediaItem>> fetchPopularTvShows({int page = 1}) async {
    return [_item(401, 'Popular Show A', 'tv')];
  }

  @override
  Future<List<MediaItem>> fetchTopRatedTvShows({int page = 1}) async {
    return [_item(501, 'Top Rated Show A', 'tv')];
  }
}

void main() {
  test('MediaItem.fromJson parses dynamic trending media_type and backdrop', () {
    final movie = MediaItem.fromJson({
      'id': 10,
      'media_type': 'movie',
      'title': 'Inception',
      'poster_path': '/poster.jpg',
      'backdrop_path': '/backdrop.jpg',
      'release_date': '2010-07-16',
      'vote_average': 8.8,
      'overview': 'Dream heist',
    });

    expect(movie.mediaType, 'movie');
    expect(movie.title, 'Inception');
    expect(movie.posterUrl, '${ApiConfig.imageBaseUrl}/poster.jpg');
    expect(movie.backdropUrl, '${ApiConfig.backdropImageBaseUrl}/backdrop.jpg');
    expect(movie.year, '2010');

    final tv = MediaItem.fromJson({
      'id': 20,
      'media_type': 'tv',
      'name': 'Severance',
      'first_air_date': '2022-02-18',
      'vote_average': 8.4,
    });

    expect(tv.mediaType, 'tv');
    expect(tv.title, 'Severance');
    expect(tv.year, '2022');
  });

  testWidgets('TrendingHeroBanner auto-scrolls to the next slide', (
    tester,
  ) async {
    const items = [
      MediaItem(id: 1, title: 'Slide One', mediaType: 'movie', year: '2025'),
      MediaItem(id: 2, title: 'Slide Two', mediaType: 'tv', year: '2025'),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TrendingHeroBanner(
            items: items,
            watchlistItems: const [],
            isWatchlistLoading: false,
            autoScrollInterval: const Duration(milliseconds: 200),
            onBookmarkTap: (_, _) {},
          ),
        ),
      ),
    );

    expect(find.text('Slide One'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Slide Two'), findsOneWidget);
  });

  testWidgets(
    'HomeTabScreen displays all sections, toggles watchlist, and opens See More',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith(_FakeAuthNotifier.new),
            mediaApiServiceProvider.overrideWithValue(_FakeMediaApiService()),
            watchlistRepositoryProvider.overrideWithValue(
              _FakeWatchlistRepository(),
            ),
          ],
          child: const MaterialApp(home: HomeTabScreen()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Welcome, Alex'), findsOneWidget);
      expect(find.text('Trending Now'), findsOneWidget);
      expect(find.text('Trending Hero One'), findsOneWidget);
      expect(find.text('Popular Movies'), findsOneWidget);
      expect(find.text('Popular Movie A'), findsOneWidget);

      final bookmarkButtons = find.byIcon(Icons.bookmark_border);
      expect(bookmarkButtons, findsWidgets);
      await tester.ensureVisible(bookmarkButtons.first);
      await tester.tap(bookmarkButtons.first);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.bookmark), findsWidgets);

      await tester.scrollUntilVisible(
        find.text('Popular TV Shows'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();

      expect(find.text('Popular TV Shows'), findsOneWidget);
      expect(find.text('Popular Show A'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Top Rated TV Shows'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();

      expect(find.text('Top Rated TV Shows'), findsOneWidget);
      expect(find.text('Top Rated Show A'), findsOneWidget);

      final seeMoreLast = find.text('See More').last;
      await tester.ensureVisible(seeMoreLast);
      await tester.tap(seeMoreLast);
      await tester.pumpAndSettle();

      expect(find.byType(CategoryMediaScreen), findsOneWidget);
      expect(find.text('Top Rated TV Shows'), findsOneWidget);
      expect(find.text('Top Rated Show A'), findsOneWidget);
    },
  );
}
