// import 'features/watchlist/data/media_api_service.dart';

// Future<void> main() async {
//   final api = MediaApiService();

//   try {
//     final movies = await api.fetchPopularMovies();

//     print('\n===== POPULAR MOVIES =====');
//     print('Total: ${movies.length}');

//     for (final movie in movies.take(5)) {
//       print('${movie.id} - ${movie.title}');
//       print('Type: ${movie.mediaType}');
//       print('Poster: ${movie.posterUrl}');
//     }

//     final tvShows = await api.fetchPopularTvShows();

//     print('\n===== POPULAR TV SHOWS =====');
//     print('Total: ${tvShows.length}');

//     for (final show in tvShows.take(5)) {
//       print('${show.id} - ${show.title}');
//     }

//     // Test 3: Search Movies
//     final searchResults = await api.searchMovies('Avatar');

//     print('\n===== SEARCH MOVIES =====');

//     for (final item in searchResults) {
//       print('${item.id} - ${item.title}');
//     }

//     final tvResults = await api.searchTvShows('Breaking Bad');

//     print('\n===== SEARCH TV =====');

//     for (final item in tvResults) {
//       print('${item.id} - ${item.title}');
//     }
//   } catch (e) {
//     print('ERROR: $e');
//   } finally {
//     api.dispose();
//   }
// }
