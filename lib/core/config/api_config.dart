class ApiConfig {
  static const String baseUrl = 'https://api.themoviedb.org';

  static const String accessToken = String.fromEnvironment('TMDB_ACCESS_TOKEN');

  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/w500';

  static const String backdropImageBaseUrl =
      'https://image.tmdb.org/t/p/w780';
}
