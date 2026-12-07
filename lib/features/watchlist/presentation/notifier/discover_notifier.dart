import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/media_api_service.dart';
import '../../domain/media_item.dart';
import '../../providers/media_api_provider.dart';

class DiscoverNotifier extends AsyncNotifier<List<MediaItem>> {
  late MediaApiService _apiService;

  @override
  Future<List<MediaItem>> build() async {
    _apiService = ref.watch(mediaApiServiceProvider);

    return _apiService.fetchPopularMovies();
  }

  Future<void> fetchMovies() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _apiService.fetchPopularMovies());
  }

  Future<void> fetchTvShows() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _apiService.fetchPopularTvShows());
  }

  Future<void> searchMovies(String query) async {
    if (query.trim().isEmpty) {
      await fetchMovies();
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _apiService.searchMovies(query));
  }

  Future<void> searchTvShows(String query) async {
    if (query.trim().isEmpty) {
      await fetchTvShows();
      return;
    }

    state = const AsyncLoading();

    state = await AsyncValue.guard(() => _apiService.searchTvShows(query));
  }
}
