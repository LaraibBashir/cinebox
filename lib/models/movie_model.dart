import 'genre_model.dart';

// One model for every movie response:
// - summary (trending, list, search): id, title, posterUrl, backdropUrl,
//   rating, releaseDate, year, runtime, genres
// - detail (/movies/{id}) also has: tagline, overview, language, voteCount,
//   director, cast, isInWatchlist
// - watchlist items also have: addedAt
// Fields that are missing in a response just get a default value.
class MovieModel {
  final int id;
  final String title;
  final String posterUrl;
  final String backdropUrl;
  final double rating;
  final String releaseDate;
  final int year;
  final int runtime;
  final List<GenreModel> genres;

  // detail only
  final String tagline;
  final String overview;
  final String language;
  final int voteCount;
  final PersonModel? director;
  final List<PersonModel> cast;
  final bool isInWatchlist;

  // watchlist only
  final String addedAt;

  MovieModel({
    required this.id,
    required this.title,
    required this.posterUrl,
    required this.backdropUrl,
    required this.rating,
    required this.releaseDate,
    required this.year,
    required this.runtime,
    required this.genres,
    this.tagline = '',
    this.overview = '',
    this.language = '',
    this.voteCount = 0,
    this.director,
    this.cast = const [],
    this.isInWatchlist = false,
    this.addedAt = '',
  });

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    final List genresJson = json['genres'] ?? [];
    final List castJson = json['cast'] ?? [];

    return MovieModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      posterUrl: json['posterUrl'] ?? '',
      backdropUrl: json['backdropUrl'] ?? '',
      // rating can come as 7.6 or 8 -> always convert to double
      rating: (json['rating'] ?? 0).toDouble(),
      releaseDate: json['releaseDate'] ?? '',
      year: json['year'] ?? 0,
      runtime: json['runtime'] ?? 0,
      genres: genresJson.map((g) => GenreModel.fromJson(g)).toList(),
      tagline: json['tagline'] ?? '',
      overview: json['overview'] ?? '',
      language: json['language'] ?? '',
      voteCount: json['voteCount'] ?? 0,
      director: json['director'] != null
          ? PersonModel.fromJson(json['director'])
          : null,
      cast: castJson.map((c) => PersonModel.fromJson(c)).toList(),
      isInWatchlist: json['isInWatchlist'] ?? false,
      addedAt: json['addedAt'] ?? '',
    );
  }

  // 111 -> "1h 51m"
  String get runtimeText {
    if (runtime == 0) return '';
    return '${runtime ~/ 60}h ${runtime % 60}m';
  }

  // "Sci-Fi · Drama"
  String get genreText {
    return genres.take(2).map((g) => g.name).join(' · ');
  }

  // "2024 · Adventure"
  String get yearAndGenre {
    final firstGenre = genres.isNotEmpty ? genres.first.name : '';
    if (firstGenre.isEmpty) return '$year';
    return '$year · $firstGenre';
  }
}

// Used for "director" and "cast" in the movie detail response.
// director: { id, name, profileUrl }
// cast item: { id, name, character, profileUrl }
class PersonModel {
  final int id;
  final String name;
  final String character;
  final String profileUrl;

  PersonModel({
    required this.id,
    required this.name,
    required this.character,
    required this.profileUrl,
  });

  factory PersonModel.fromJson(Map<String, dynamic> json) {
    return PersonModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      character: json['character'] ?? '',
      profileUrl: json['profileUrl'] ?? '',
    );
  }

  String get initials {
    final parts = name.trim().split(' ');
    String result = '';
    for (final part in parts) {
      if (part.isNotEmpty && result.length < 2) {
        result += part[0].toUpperCase();
      }
    }
    return result;
  }
}
