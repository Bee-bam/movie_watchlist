import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/watchlist_item.dart';
import '../presentation/notifier/watchlist_notifier.dart';

final watchlistProvider =
    AsyncNotifierProvider.family<WatchlistNotifier, List<WatchlistItem>, int>(
      WatchlistNotifier.new,
    );
