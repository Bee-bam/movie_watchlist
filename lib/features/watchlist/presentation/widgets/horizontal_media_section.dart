import 'package:flutter/material.dart';

import '../../domain/media_item.dart';
import '../../domain/watchlist_item.dart';
import 'media_poster_card.dart';

/// Horizontal scrollable section with a title, "See More" action, and cards.
class HorizontalMediaSection extends StatelessWidget {
  const HorizontalMediaSection({
    super.key,
    required this.title,
    required this.items,
    required this.watchlistItems,
    required this.isWatchlistLoading,
    required this.onSeeMore,
    required this.onBookmarkTap,
  });

  final String title;
  final List<MediaItem> items;
  final List<WatchlistItem> watchlistItems;
  final bool isWatchlistLoading;
  final VoidCallback onSeeMore;
  final void Function(MediaItem item, WatchlistItem? savedItem) onBookmarkTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: onSeeMore,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('See More'),
                    SizedBox(width: 2),
                    Icon(Icons.chevron_right, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Text('No items available'),
          )
        else
          SizedBox(
            height: 255,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = items[index];
                final savedItem = findSavedWatchlistItem(watchlistItems, item);

                return SizedBox(
                  width: 132,
                  child: MediaPosterCard(
                    item: item,
                    isSaved: savedItem != null,
                    isWatchlistLoading: isWatchlistLoading,
                    onBookmarkTap: () => onBookmarkTap(item, savedItem),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
