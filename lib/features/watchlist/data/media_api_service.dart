import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';
import '../domain/media_item.dart';

/// Supported TMDB media feed categories for the home screen and "See More".
enum MediaCategory {
  trending('Trending Now'),
  popularMovies('Popular Movies'),
  topRatedMovies('Top Rated Movies'),
  popularTvShows('Popular TV Shows'),
  topRatedTvShows('Top Rated TV Shows');

  const MediaCategory(this.title);
  final String title;
}

class MediaApiService {
  final http.Client _client;

  MediaApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> _get(
    String endpoint, {
    Map<String, String>? queryParameters,
  }) async {
    if (ApiConfig.accessToken.isEmpty) {
      throw Exception('TMDB Access Token is missing');
    }

    final uri = Uri.https('api.themoviedb.org', endpoint, queryParameters);

    final response = await _client.get(
      uri,
      headers: {
        'Authorization': 'Bearer ${ApiConfig.accessToken}',
        'accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception('TMDB Error: ${response.statusCode} - ${response.body}');
  }

  Future<List<MediaItem>> _fetchMedia(
    String endpoint,
    String? mediaType, {
    Map<String, String>? queryParameters,
  }) async {
    final data = await _get(endpoint, queryParameters: queryParameters);

    final results = (data['results'] as List<dynamic>?) ?? const [];

    return results
        .whereType<Map<String, dynamic>>()
        .where((json) {
          if (mediaType != null) return true;
          final type = json['media_type'];
          return type == 'movie' || type == 'tv';
        })
        .map((json) => MediaItem.fromJson(json, mediaType))
        .toList();
  }

  Future<List<MediaItem>> fetchTrending({int page = 1}) {
    return _fetchMedia(
      '/3/trending/all/day',
      null,
      queryParameters: {'page': '$page'},
    );
  }

  Future<List<MediaItem>> fetchPopularMovies({int page = 1}) {
    return _fetchMedia(
      '/3/movie/popular',
      'movie',
      queryParameters: {'page': '$page'},
    );
  }

  Future<List<MediaItem>> fetchTopRatedMovies({int page = 1}) {
    return _fetchMedia(
      '/3/movie/top_rated',
      'movie',
      queryParameters: {'page': '$page'},
    );
  }

  Future<List<MediaItem>> fetchPopularTvShows({int page = 1}) {
    return _fetchMedia(
      '/3/tv/popular',
      'tv',
      queryParameters: {'page': '$page'},
    );
  }

  Future<List<MediaItem>> fetchTopRatedTvShows({int page = 1}) {
    return _fetchMedia(
      '/3/tv/top_rated',
      'tv',
      queryParameters: {'page': '$page'},
    );
  }

  /// Fetches a page of media items for the given [category].
  Future<List<MediaItem>> fetchByCategory(
    MediaCategory category, {
    int page = 1,
  }) {
    return switch (category) {
      MediaCategory.trending => fetchTrending(page: page),
      MediaCategory.popularMovies => fetchPopularMovies(page: page),
      MediaCategory.topRatedMovies => fetchTopRatedMovies(page: page),
      MediaCategory.popularTvShows => fetchPopularTvShows(page: page),
      MediaCategory.topRatedTvShows => fetchTopRatedTvShows(page: page),
    };
  }

  Future<List<MediaItem>> searchMovies(String query) {
    return _fetchMedia(
      '/3/search/movie',
      'movie',
      queryParameters: {'query': query},
    );
  }

  Future<List<MediaItem>> searchTvShows(String query) {
    return _fetchMedia('/3/search/tv', 'tv', queryParameters: {'query': query});
  }

  void dispose() {
    _client.close();
  }
}
