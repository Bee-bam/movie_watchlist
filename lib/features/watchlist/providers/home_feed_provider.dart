import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/home_feed_state.dart';
import '../presentation/notifier/home_feed_notifier.dart';

final homeFeedProvider =
    AsyncNotifierProvider<HomeFeedNotifier, HomeFeedState>(
      HomeFeedNotifier.new,
    );
