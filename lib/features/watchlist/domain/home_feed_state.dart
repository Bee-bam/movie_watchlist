import '../data/media_api_service.dart';
import 'media_item.dart';

/// Aggregated media lists displayed on the Home feed.
class HomeFeedState {
  final List<MediaItem> trending;
  final List<MediaItem> popularMovies;
  final List<MediaItem> topRatedMovies;
  final List<MediaItem> popularTvShows;
  final List<MediaItem> topRatedTvShows;

  const HomeFeedState({
    required this.trending,
    required this.popularMovies,
    required this.topRatedMovies,
    required this.popularTvShows,
    required this.topRatedTvShows,
  });

  List<MediaItem> itemsFor(MediaCategory category) {
    return switch (category) {
      MediaCategory.trending => trending,
      MediaCategory.popularMovies => popularMovies,
      MediaCategory.topRatedMovies => topRatedMovies,
      MediaCategory.popularTvShows => popularTvShows,
      MediaCategory.topRatedTvShows => topRatedTvShows,
    };
  }
}
