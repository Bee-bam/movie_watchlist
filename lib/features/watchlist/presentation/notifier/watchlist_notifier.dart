import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/watchlist_respository.dart';
import '../../domain/watchlist_item.dart';
import '../../providers/watchlist_repository_provider.dart';

class WatchlistNotifier extends AsyncNotifier<List<WatchlistItem>> {
  WatchlistNotifier(this.userId);

  final int userId;
  late WatchlistRepository _repository;

  @override
  Future<List<WatchlistItem>> build() async {
    _repository = ref.watch(watchlistRepositoryProvider);

    return _repository.getWatchlist(userId);
  }

  Future<void> loadWatchlist() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repository.getWatchlist(userId));
  }

  Future<void> addToWatchlist({
    required int mediaId,
    required String mediaType,
    required String title,
    String? posterPath,
    double? rating,
    String? year,
  }) async {
    final alreadyExists = await _repository.isInWatchlist(
      userId: userId,
      mediaId: mediaId,
      mediaType: mediaType,
    );

    if (alreadyExists) return;

    await _repository.addToWatchlist(
      userId: userId,
      mediaId: mediaId,
      mediaType: mediaType,
      title: title,
      posterPath: posterPath,
      rating: rating,
      year: year,
    );

    await loadWatchlist();
  }

  Future<void> removeFromWatchlist(int id) async {
    await _repository.removeFromWatchlist(id);
    await loadWatchlist();
  }

  Future<void> toggleWatched(WatchlistItem item) async {
    await _repository.toggleWatched(id: item.id, isWatched: !item.isWatched);

    await loadWatchlist();
  }
}
