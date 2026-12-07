import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../widgets/watchlist_title.dart';
import '../../providers/watchlist_provider.dart';

class WatchlistScreen extends ConsumerStatefulWidget {
  const WatchlistScreen({
    super.key,
    required this.userId,
  });

  final int userId;

  @override
  ConsumerState<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends ConsumerState<WatchlistScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final watchlistState = ref.watch(watchlistProvider(widget.userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Watchlist'),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              children: ['All', 'Movies', 'TV Shows'].map((filter) {
                return ChoiceChip(
                  label: Text(filter),
                  selected: _selectedFilter == filter,
                  onSelected: (_) {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  },
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: watchlistState.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),

              error: (error, stackTrace) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 12),
                    const Text('Something went wrong'),
                    TextButton(
                      onPressed: () {
                        ref.invalidate(
                          watchlistProvider(widget.userId),
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),

              data: (watchlist) {
                final filteredWatchlist = switch (_selectedFilter) {
                  'Movies' => watchlist
                      .where((item) => item.mediaType == 'movie')
                      .toList(),

                  'TV Shows' => watchlist
                      .where((item) => item.mediaType == 'tv')
                      .toList(),

                  _ => watchlist,
                };

                if (filteredWatchlist.isEmpty) {
                  return const Center(
                    child: Text('No items found'),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () {
                    return ref
                        .read(watchlistProvider(widget.userId).notifier)
                        .loadWatchlist();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filteredWatchlist.length,
                    itemBuilder: (context, index) {
                      final item = filteredWatchlist[index];

                      return WatchlistTile(
                        item: item,
                        onToggleWatched: () {
                          ref
                              .read(watchlistProvider(widget.userId).notifier)
                              .toggleWatched(item);
                        },
                        onRemove: () {
                          ref
                              .read(watchlistProvider(widget.userId).notifier)
                              .removeFromWatchlist(item.id);
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}