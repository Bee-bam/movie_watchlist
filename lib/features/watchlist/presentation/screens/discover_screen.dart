import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/watchlist_item.dart';
import '../../providers/discover_provider.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/watchlist_provider.dart';
import '../widgets/media_poster_card.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedType = 'movie';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _changeType(String type) {
    setState(() {
      _selectedType = type;
      _searchController.clear();
    });

    if (type == 'movie') {
      ref.read(discoverProvider.notifier).fetchMovies();
    } else {
      ref.read(discoverProvider.notifier).fetchTvShows();
    }
  }

  void _search(String query) {
    if (_selectedType == 'movie') {
      ref.read(discoverProvider.notifier).searchMovies(query);
    } else {
      ref.read(discoverProvider.notifier).searchTvShows(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final discoverState = ref.watch(discoverProvider);
    final authState = ref.watch(authProvider);
    final user = authState.user;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login first'),
        ),
      );
    }

    final watchlistState = ref.watch(
      watchlistProvider(user.id),
    );

    final watchlistItems = watchlistState.when(
      data: (items) => items,
      loading: () => const <WatchlistItem>[],
      error: (error, stackTrace) => const <WatchlistItem>[],
    );

    final isWatchlistLoading = watchlistState.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Discover'), centerTitle: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onSubmitted: _search,
              decoration: InputDecoration(
                hintText: 'Search movies or TV shows...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          Row(
            children: [
              Expanded(child: _buildTab('Movies', 'movie')),
              Expanded(child: _buildTab('TV Shows', 'tv')),
            ],
          ),

          const SizedBox(height: 16),

          Expanded(
            child: discoverState.when(
              loading: () => const Center(child: CircularProgressIndicator()),

              error: (error, stackTrace) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: $error'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        _changeType(_selectedType);
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),

              data: (items) {
                if (items.isEmpty) {
                  return const Center(child: Text('No results found'));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final mediaItem = items[index];
                    final savedItem = findSavedWatchlistItem(
                      watchlistItems,
                      mediaItem,
                    );

                    return MediaPosterCard(
                      item: mediaItem,
                      isSaved: savedItem != null,
                      isWatchlistLoading: isWatchlistLoading,
                      onBookmarkTap: () => toggleWatchlistItem(
                        ref,
                        userId: user.id,
                        media: mediaItem,
                        savedItem: savedItem,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String title, String type) {
    final isSelected = _selectedType == type;

    return GestureDetector(
      onTap: () => _changeType(type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}