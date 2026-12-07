import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/watchlist_respository.dart';

final watchlistRepositoryProvider = Provider<WatchlistRepository>((ref) {
  return WatchlistRepository();
});
