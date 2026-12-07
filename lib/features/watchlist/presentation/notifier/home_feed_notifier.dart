import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/media_api_service.dart';
import '../../domain/home_feed_state.dart';
import '../../providers/media_api_provider.dart';

/// Loads and refreshes the Home feed sections concurrently.
class HomeFeedNotifier extends AsyncNotifier<HomeFeedState> {
  late MediaApiService _apiService;

  @override
  Future<HomeFeedState> build() async {
    _apiService = ref.watch(mediaApiServiceProvider);
    return _fetchFeed();
  }

  Future<HomeFeedState> _fetchFeed() async {
    final results = await Future.wait([
      _apiService.fetchTrending(),
      _apiService.fetchPopularMovies(),
      _apiService.fetchTopRatedMovies(),
      _apiService.fetchPopularTvShows(),
      _apiService.fetchTopRatedTvShows(),
    ]);

    return HomeFeedState(
      trending: results[0],
      popularMovies: results[1],
      topRatedMovies: results[2],
      popularTvShows: results[3],
      topRatedTvShows: results[4],
    );
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetchFeed);
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_fetchFeed);
  }
}
