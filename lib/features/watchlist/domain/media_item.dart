import '../../../core/config/api_config.dart';

class MediaItem {
  final int id;
  final String title;
  final String mediaType;
  final String? posterUrl;
  final String? backdropUrl;
  final String? overview;
  final double? rating;
  final String? year;

  const MediaItem({
    required this.id,
    required this.title,
    required this.mediaType,
    this.posterUrl,
    this.backdropUrl,
    this.overview,
    this.rating,
    this.year,
  });

  factory MediaItem.fromJson(Map<String, dynamic> json, [String? mediaType]) {
    final resolvedType = mediaType ?? (json['media_type'] as String? ?? 'movie');
    final posterPath = json['poster_path'] as String?;
    final backdropPath = json['backdrop_path'] as String?;
    final date = resolvedType == 'movie'
        ? json['release_date'] as String?
        : json['first_air_date'] as String?;

    return MediaItem(
      id: json['id'] as int,
      title:
          (resolvedType == 'movie' ? json['title'] : json['name']) as String? ??
          'Unknown',
      mediaType: resolvedType,
      posterUrl: posterPath != null && posterPath.isNotEmpty
          ? '${ApiConfig.imageBaseUrl}$posterPath'
          : null,
      backdropUrl: backdropPath != null && backdropPath.isNotEmpty
          ? '${ApiConfig.backdropImageBaseUrl}$backdropPath'
          : null,
      overview: json['overview'] as String?,
      rating: (json['vote_average'] as num?)?.toDouble(),
      year: date != null && date.length >= 4 ? date.substring(0, 4) : null,
    );
  }
}
