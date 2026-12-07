import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/media_item.dart';
import '../../domain/watchlist_item.dart';
import '../../providers/watchlist_provider.dart';

/// Finds the matching [WatchlistItem] for [media], or null if not saved.
WatchlistItem? findSavedWatchlistItem(
  List<WatchlistItem> watchlist,
  MediaItem media,
) {
  for (final saved in watchlist) {
    if (saved.mediaId == media.id && saved.mediaType == media.mediaType) {
      return saved;
    }
  }
  return null;
}

/// Adds or removes [media] from the user's watchlist based on [savedItem].
void toggleWatchlistItem(
  WidgetRef ref, {
  required int userId,
  required MediaItem media,
  required WatchlistItem? savedItem,
}) {
  final notifier = ref.read(watchlistProvider(userId).notifier);

  if (savedItem != null) {
    notifier.removeFromWatchlist(savedItem.id);
    return;
  }

  notifier.addToWatchlist(
    mediaId: media.id,
    mediaType: media.mediaType,
    title: media.title,
    posterPath: media.posterUrl,
    rating: media.rating,
    year: media.year,
  );
}

/// Reusable poster card with a watchlist bookmark toggle and metadata footer.
class MediaPosterCard extends StatelessWidget {
  const MediaPosterCard({
    super.key,
    required this.item,
    required this.isSaved,
    required this.isWatchlistLoading,
    required this.onBookmarkTap,
  });

  final MediaItem item;
  final bool isSaved;
  final bool isWatchlistLoading;
  final VoidCallback onBookmarkTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: double.infinity,
                  height: double.infinity,
                  child: item.posterUrl != null
                      ? Image.network(
                          item.posterUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) {
                            return Container(
                              color: Colors.grey.shade300,
                              child: const Center(
                                child: Icon(Icons.broken_image),
                              ),
                            );
                          },
                        )
                      : Container(
                          color: Colors.grey.shade300,
                          child: const Center(child: Icon(Icons.movie)),
                        ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Material(
                  color: Colors.black54,
                  shape: const CircleBorder(),
                  child: IconButton(
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    padding: EdgeInsets.zero,
                    iconSize: 20,
                    onPressed: isWatchlistLoading ? null : onBookmarkTap,
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: Colors.white,
                    ),
                    tooltip: isSaved
                        ? 'Remove from Watchlist'
                        : 'Add to Watchlist',
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          item.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        const SizedBox(height: 2),
        Text(
          '${item.year ?? 'Unknown'} • ★ ${item.rating?.toStringAsFixed(1) ?? 'N/A'}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
        ),
      ],
    );
  }
}
