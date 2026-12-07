import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../data/media_api_service.dart';
import '../../domain/watchlist_item.dart';
import '../../providers/home_feed_provider.dart';
import '../../providers/watchlist_provider.dart';
import '../widgets/horizontal_media_section.dart';
import '../widgets/media_poster_card.dart';
import '../widgets/trending_hero_banner.dart';
import 'category_media_screen.dart';

class HomeTabScreen extends ConsumerWidget {
  const HomeTabScreen({super.key});

  static const List<MediaCategory> _sections = [
    MediaCategory.popularMovies,
    MediaCategory.topRatedMovies,
    MediaCategory.popularTvShows,
    MediaCategory.topRatedTvShows,
  ];

  void _openCategory(BuildContext context, MediaCategory category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryMediaScreen(category: category),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please login first')));
    }

    final homeFeedState = ref.watch(homeFeedProvider);
    final watchlistState = ref.watch(watchlistProvider(user.id));

    final watchlistItems = watchlistState.when(
      data: (items) => items,
      loading: () => const <WatchlistItem>[],
      error: (_, _) => const <WatchlistItem>[],
    );
    final isWatchlistLoading = watchlistState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Movie Watchlist'),
            Text(
              'Welcome, ${user.username}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: homeFeedState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error: $error', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    ref.read(homeFeedProvider.notifier).retry();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (feed) {
          return RefreshIndicator(
            onRefresh: () => ref.read(homeFeedProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              children: [
                TrendingHeroBanner(
                  items: feed.trending,
                  watchlistItems: watchlistItems,
                  isWatchlistLoading: isWatchlistLoading,
                  onSeeMore: () =>
                      _openCategory(context, MediaCategory.trending),
                  onBookmarkTap: (item, savedItem) => toggleWatchlistItem(
                    ref,
                    userId: user.id,
                    media: item,
                    savedItem: savedItem,
                  ),
                ),
                const SizedBox(height: 20),
                for (final category in _sections) ...[
                  HorizontalMediaSection(
                    title: category.title,
                    items: feed.itemsFor(category),
                    watchlistItems: watchlistItems,
                    isWatchlistLoading: isWatchlistLoading,
                    onSeeMore: () => _openCategory(context, category),
                    onBookmarkTap: (item, savedItem) => toggleWatchlistItem(
                      ref,
                      userId: user.id,
                      media: item,
                      savedItem: savedItem,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
