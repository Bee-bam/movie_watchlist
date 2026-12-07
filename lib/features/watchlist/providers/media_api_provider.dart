import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/media_api_service.dart';

final mediaApiServiceProvider = Provider<MediaApiService>((ref) {
  final service = MediaApiService();

  ref.onDispose(service.dispose);

  return service;
});
