import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:movie_watchlist/features/auth/data/auth_local_repository.dart';
import 'package:movie_watchlist/features/auth/domain/app_user.dart';
import 'package:movie_watchlist/features/auth/presentation/screens/home_screen.dart';
import 'package:movie_watchlist/features/auth/presentation/screens/login_screen.dart';
import 'package:movie_watchlist/features/auth/presentation/screens/register_screen.dart';
import 'package:movie_watchlist/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:movie_watchlist/features/auth/providers/auth_provider.dart';
import 'package:movie_watchlist/features/watchlist/data/media_api_service.dart';
import 'package:movie_watchlist/features/watchlist/data/watchlist_respository.dart';
import 'package:movie_watchlist/features/watchlist/domain/media_item.dart';
import 'package:movie_watchlist/features/watchlist/domain/watchlist_item.dart';
import 'package:movie_watchlist/features/watchlist/providers/media_api_provider.dart';
import 'package:movie_watchlist/features/watchlist/providers/watchlist_repository_provider.dart';
import 'package:movie_watchlist/main.dart';

class _DummyHttpClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    throw UnimplementedError();
  }
}

class _FakeAuthRepository extends AuthLocalRepository {
  _FakeAuthRepository({AppUser? initialUser}) : _currentUser = initialUser;

  final Map<String, ({AppUser user, String password})> _usersByEmail = {};
  AppUser? _currentUser;
  int _nextUserId = 1;

  @override
  Future<AppUser?> getCurrentUser() async => _currentUser;

  @override
  Future<AppUser> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (_usersByEmail.containsKey(cleanEmail)) {
      throw Exception('Email already exists');
    }

    final user = AppUser(
      id: _nextUserId++,
      username: username.trim(),
      email: cleanEmail,
    );
    _usersByEmail[cleanEmail] = (user: user, password: password);
    return user;
  }

  @override
  Future<AppUser> login(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    final record = _usersByEmail[cleanEmail];
    if (record == null || record.password != password) {
      throw Exception('Invalid email or password');
    }
    _currentUser = record.user;
    return record.user;
  }

  @override
  Future<void> clearSession() async {
    _currentUser = null;
  }
}

class _FakeMediaApiService extends MediaApiService {
  _FakeMediaApiService() : super(client: _DummyHttpClient());

  static const _movie = MediaItem(
    id: 1,
    title: 'Mock Movie',
    mediaType: 'movie',
    rating: 8.2,
    year: '2024',
  );

  static const _tvShow = MediaItem(
    id: 2,
    title: 'Mock TV Show',
    mediaType: 'tv',
    rating: 8.9,
    year: '2025',
  );

  @override
  Future<List<MediaItem>> fetchTrending({int page = 1}) async => [_movie];

  @override
  Future<List<MediaItem>> fetchPopularMovies({int page = 1}) async => [_movie];

  @override
  Future<List<MediaItem>> fetchTopRatedMovies({int page = 1}) async => [_movie];

  @override
  Future<List<MediaItem>> fetchPopularTvShows({int page = 1}) async => [_tvShow];

  @override
  Future<List<MediaItem>> fetchTopRatedTvShows({int page = 1}) async => [_tvShow];
}

class _FakeWatchlistRepository extends WatchlistRepository {
  _FakeWatchlistRepository([List<WatchlistItem>? seed])
    : _items = List<WatchlistItem>.from(seed ?? const []);

  final List<WatchlistItem> _items;

  @override
  Future<List<WatchlistItem>> getWatchlist(int userId) async {
    return _items.where((item) => item.userId == userId).toList();
  }
}

Widget _buildTestApp({
  required _FakeAuthRepository authRepository,
  _FakeWatchlistRepository? watchlistRepository,
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(authRepository),
      mediaApiServiceProvider.overrideWithValue(_FakeMediaApiService()),
      watchlistRepositoryProvider.overrideWithValue(
        watchlistRepository ?? _FakeWatchlistRepository(),
      ),
    ],
    child: const MyApp(),
  );
}

void main() {
  testWidgets(
    'Unauthenticated app starts at LoginScreen and registration returns to LoginScreen without auto-login',
    (tester) async {
      final authRepository = _FakeAuthRepository();

      await tester.pumpWidget(_buildTestApp(authRepository: authRepository));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Welcome Back!'), findsOneWidget);

      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(find.text('Create your account'), findsOneWidget);

      final fields = find.byType(AuthTextField);
      await tester.enterText(fields.at(0), 'Jane Doe');
      await tester.enterText(fields.at(1), 'jane@example.com');
      await tester.enterText(fields.at(2), 'password123');
      await tester.enterText(fields.at(3), 'password123');

      await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.pumpAndSettle();

      expect(
        find.text('Account created successfully! Please login.'),
        findsOneWidget,
      );
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(RegisterScreen), findsNothing);
      expect(find.byType(HomeScreen), findsNothing);

      // Logging in after registration should land cleanly on HomeScreen.
      final loginFields = find.byType(AuthTextField);
      await tester.enterText(loginFields.at(0), 'jane@example.com');
      await tester.enterText(loginFields.at(1), 'password123');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('Welcome, Jane Doe'), findsOneWidget);
    },
  );

  testWidgets(
    'Authenticated user can navigate across Home, Discover, Watchlist, and Profile tabs',
    (tester) async {
      const user = AppUser(id: 1, username: 'Alex', email: 'alex@example.com');
      final authRepository = _FakeAuthRepository(initialUser: user);
      final watchlistRepository = _FakeWatchlistRepository(const [
        WatchlistItem(
          id: 1,
          userId: 1,
          mediaId: 10,
          mediaType: 'movie',
          title: 'Saved Movie',
          rating: 8.1,
          year: '2023',
          isWatched: false,
        ),
        WatchlistItem(
          id: 2,
          userId: 1,
          mediaId: 20,
          mediaType: 'tv',
          title: 'Saved Series',
          rating: 9.0,
          year: '2024',
          isWatched: true,
        ),
      ]);

      await tester.pumpWidget(
        _buildTestApp(
          authRepository: authRepository,
          watchlistRepository: watchlistRepository,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Welcome, Alex'), findsOneWidget);
      expect(find.text('Trending Now'), findsOneWidget);

      await tester.tap(find.text('Discover'));
      await tester.pumpAndSettle();
      expect(find.text('Search movies or TV shows...'), findsOneWidget);
      expect(find.text('Mock Movie'), findsWidgets);

      await tester.tap(find.text('Watchlist'));
      await tester.pumpAndSettle();
      expect(find.text('My Watchlist'), findsOneWidget);
      expect(find.text('Saved Movie'), findsOneWidget);
      expect(find.text('Saved Series'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'TV Shows'));
      await tester.pumpAndSettle();
      expect(find.text('Saved Movie'), findsNothing);
      expect(find.text('Saved Series'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('My Account'), findsOneWidget);
      expect(find.text('alex@example.com'), findsWidgets);
    },
  );
}
