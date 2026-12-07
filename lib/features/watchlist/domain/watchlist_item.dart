class WatchlistItem {
  final int id;
  final int userId;
  final int mediaId;
  final String mediaType;
  final String title;
  final String? posterPath;
  final bool isWatched;
  final double? rating;
  final String? year;

  const WatchlistItem({
    required this.id,
    required this.userId,
    required this.mediaId,
    required this.mediaType,
    required this.title,
    this.posterPath,
    this.rating,
    this.year,
    required this.isWatched,
  });

  factory WatchlistItem.fromMap(Map<String, dynamic> map) {
    return WatchlistItem(
      id: map['id'] as int,
      userId: map['user_id'] as int,
      mediaId: map['media_id'] as int,
      mediaType: map['media_type'] as String,
      title: map['title'] as String,
      posterPath: map['poster_path'] as String?,
      rating: map['rating'] != null
      ? (map['rating'] as num).toDouble()
      : null,
      year: map['year'] as String?,
      isWatched: (map['is_watched'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'media_id': mediaId,
      'media_type': mediaType,
      'title': title,
      'poster_path': posterPath,
      'is_watched': isWatched ? 1 : 0,
      'rating': rating,
      'year': year,
    };
  }
}
