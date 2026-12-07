import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/media_api_service.dart';
import '../../domain/media_item.dart';
import '../../providers/media_api_provider.dart';

/// Paginated list state for the "See More" category screen.
class CategoryMediaState {
  final List<MediaItem> items;
  final int currentPage;
  final bool isLoadingMore;
  final bool hasMore;

  const CategoryMediaState({
    required this.items,
    required this.currentPage,
    this.isLoadingMore = false,
    this.hasMore = true,
  });

  CategoryMediaState copyWith({
    List<MediaItem>? items,
    int? currentPage,
    bool? isLoadingMore,
    bool? hasMore,
  }) {
    return CategoryMediaState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

/// Manages paginated fetching for a single [MediaCategory].
class CategoryMediaNotifier extends AsyncNotifier<CategoryMediaState> {
  CategoryMediaNotifier(this.category);

  final MediaCategory category;
  late MediaApiService _apiService;

  @override
  Future<CategoryMediaState> build() async {
    _apiService = ref.watch(mediaApiServiceProvider);
    final firstPage = await _apiService.fetchByCategory(category, page: 1);

    return CategoryMediaState(
      items: firstPage,
      currentPage: 1,
      hasMore: firstPage.isNotEmpty,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final firstPage = await _apiService.fetchByCategory(category, page: 1);
      return CategoryMediaState(
        items: firstPage,
        currentPage: 1,
        hasMore: firstPage.isNotEmpty,
      );
    });
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.isLoadingMore || !current.hasMore) {
      return;
    }

    state = AsyncData(current.copyWith(isLoadingMore: true));

    try {
      final nextPage = current.currentPage + 1;
      final incoming = await _apiService.fetchByCategory(
        category,
        page: nextPage,
      );

      final seenKeys = current.items
          .map((item) => '${item.mediaType}:${item.id}')
          .toSet();
      final uniqueIncoming = incoming
          .where((item) => seenKeys.add('${item.mediaType}:${item.id}'))
          .toList();

      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...uniqueIncoming],
          currentPage: nextPage,
          isLoadingMore: false,
          hasMore: incoming.isNotEmpty,
        ),
      );
    } catch (_) {
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }
}
