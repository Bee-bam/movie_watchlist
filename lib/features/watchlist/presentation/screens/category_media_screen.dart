import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../data/media_api_service.dart';
import '../../domain/watchlist_item.dart';
import '../../providers/category_media_provider.dart';
import '../../providers/watchlist_provider.dart';
import '../widgets/media_poster_card.dart';

class CategoryMediaScreen extends ConsumerStatefulWidget {
  const CategoryMediaScreen({super.key, required this.category});

  final MediaCategory category;

  @override
  ConsumerState<CategoryMediaScreen> createState() =>
      _CategoryMediaScreenState();
}

class _CategoryMediaScreenState extends ConsumerState<CategoryMediaScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      ref.read(categoryMediaProvider(widget.category).notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please login first')));
    }

    final categoryState = ref.watch(categoryMediaProvider(widget.category));
    final watchlistState = ref.watch(watchlistProvider(user.id));

    final watchlistItems = watchlistState.when(
      data: (items) => items,
      loading: () => const <WatchlistItem>[],
      error: (_, _) => const <WatchlistItem>[],
    );
    final isWatchlistLoading = watchlistState.isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(widget.category.title)),
      body: categoryState.when(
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
                    ref
                        .read(categoryMediaProvider(widget.category).notifier)
                        .refresh();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (feedState) {
          if (feedState.items.isEmpty) {
            return const Center(child: Text('No results found'));
          }

          return RefreshIndicator(
            onRefresh: () {
              return ref
                  .read(categoryMediaProvider(widget.category).notifier)
                  .refresh();
            },
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.65,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 16,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final mediaItem = feedState.items[index];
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
                    }, childCount: feedState.items.length),
                  ),
                ),
                if (feedState.isLoadingMore)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
