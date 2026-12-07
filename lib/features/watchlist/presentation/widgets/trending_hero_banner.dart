import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/media_item.dart';
import '../../domain/watchlist_item.dart';
import 'media_poster_card.dart';

/// Auto-scrolling hero carousel highlighting trending movies and TV shows.
class TrendingHeroBanner extends StatefulWidget {
  const TrendingHeroBanner({
    super.key,
    required this.items,
    required this.watchlistItems,
    required this.isWatchlistLoading,
    required this.onBookmarkTap,
    this.onSeeMore,
    this.autoScrollInterval = const Duration(seconds: 4),
    this.maxSlides = 8,
  });

  final List<MediaItem> items;
  final List<WatchlistItem> watchlistItems;
  final bool isWatchlistLoading;
  final void Function(MediaItem item, WatchlistItem? savedItem) onBookmarkTap;
  final VoidCallback? onSeeMore;
  final Duration autoScrollInterval;
  final int maxSlides;

  @override
  State<TrendingHeroBanner> createState() => _TrendingHeroBannerState();
}

class _TrendingHeroBannerState extends State<TrendingHeroBanner> {
  late final PageController _pageController;
  Timer? _autoScrollTimer;
  int _currentPage = 0;
  bool _isUserInteracting = false;

  List<MediaItem> get _bannerItems =>
      widget.items.take(widget.maxSlides).toList(growable: false);

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.92);
    _startAutoScroll();
  }

  @override
  void didUpdateWidget(covariant TrendingHeroBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    final count = _bannerItems.length;
    if (count == 0) {
      _currentPage = 0;
      _stopAutoScroll();
      return;
    }

    if (_currentPage >= count) {
      _currentPage = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }

    if (oldWidget.items.length != widget.items.length ||
        oldWidget.autoScrollInterval != widget.autoScrollInterval) {
      _startAutoScroll();
    }
  }

  void _startAutoScroll() {
    _stopAutoScroll();
    if (_bannerItems.length <= 1) return;

    _autoScrollTimer = Timer.periodic(widget.autoScrollInterval, (_) {
      if (!mounted || _isUserInteracting || !_pageController.hasClients) {
        return;
      }

      final count = _bannerItems.length;
      if (count <= 1) return;

      final nextPage = (_currentPage + 1) % count;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _stopAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
  }

  @override
  void dispose() {
    _stopAutoScroll();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bannerItems = _bannerItems;
    if (bannerItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Trending Now',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              if (widget.onSeeMore != null)
                TextButton(
                  onPressed: widget.onSeeMore,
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
        SizedBox(
          height: 220,
          child: Listener(
            onPointerDown: (_) => _isUserInteracting = true,
            onPointerUp: (_) => _isUserInteracting = false,
            onPointerCancel: (_) => _isUserInteracting = false,
            child: PageView.builder(
              controller: _pageController,
              itemCount: bannerItems.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                final item = bannerItems[index];
                final savedItem = findSavedWatchlistItem(
                  widget.watchlistItems,
                  item,
                );

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: _HeroBannerSlide(
                    item: item,
                    isSaved: savedItem != null,
                    isWatchlistLoading: widget.isWatchlistLoading,
                    onBookmarkTap: () => widget.onBookmarkTap(item, savedItem),
                  ),
                );
              },
            ),
          ),
        ),
        if (bannerItems.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(bannerItems.length, (index) {
              final isActive = index == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: isActive
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _HeroBannerSlide extends StatelessWidget {
  const _HeroBannerSlide({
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
    final imageUrl = item.backdropUrl ?? item.posterUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null)
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: Colors.grey.shade800,
                child: const Center(
                  child: Icon(Icons.movie, color: Colors.white54, size: 48),
                ),
              ),
            )
          else
            Container(
              color: Colors.grey.shade800,
              child: const Center(
                child: Icon(Icons.movie, color: Colors.white54, size: 48),
              ),
            ),

          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black26,
                  Colors.transparent,
                  Colors.black87,
                ],
                stops: [0.0, 0.35, 1.0],
              ),
            ),
          ),

          Positioned(
            top: 12,
            left: 12,
            child: Row(
              children: [
                _BadgeChip(
                  label: item.mediaType == 'tv' ? 'TV SHOW' : 'MOVIE',
                  color: Theme.of(context).colorScheme.primary,
                ),
                if (item.rating != null) ...[
                  const SizedBox(width: 8),
                  _BadgeChip(
                    label: '★ ${item.rating!.toStringAsFixed(1)}',
                    color: Colors.black54,
                  ),
                ],
              ],
            ),
          ),

          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.black54,
              shape: const CircleBorder(),
              child: IconButton(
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

          Positioned(
            left: 14,
            right: 14,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (item.year != null || (item.overview?.isNotEmpty ?? false))
                  const SizedBox(height: 4),
                if (item.overview != null && item.overview!.isNotEmpty)
                  Text(
                    item.overview!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  )
                else if (item.year != null)
                  Text(
                    item.year!,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
