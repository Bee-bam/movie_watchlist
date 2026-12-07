import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/media_api_service.dart';
import '../presentation/notifier/category_media_notifier.dart';

final categoryMediaProvider = AsyncNotifierProvider.family<
    CategoryMediaNotifier, CategoryMediaState, MediaCategory>(
  CategoryMediaNotifier.new,
);
