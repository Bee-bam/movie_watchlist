import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/media_item.dart';
import '../presentation/notifier/discover_notifier.dart';

final discoverProvider =
    AsyncNotifierProvider<DiscoverNotifier, List<MediaItem>>(
      DiscoverNotifier.new,
    );
