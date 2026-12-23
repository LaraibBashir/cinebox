// GET /movies/{id}/reviews -> data.reviews: [ {...}, ... ]
// Each review: id, movieId, userName, rating, comment, createdAt, isMine
class ReviewModel {
  final int id;
  final int movieId;
  final String userName;
  final int rating;
  final String comment;
  final String createdAt;
  final bool isMine;

  ReviewModel({
    required this.id,
    required this.movieId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.isMine,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'] ?? 0,
      movieId: json['movieId'] ?? 0,
      userName: json['userName'] ?? '',
      rating: (json['rating'] ?? 0).toInt(),
      comment: json['comment'] ?? '',
      createdAt: json['createdAt'] ?? '',
      isMine: json['isMine'] ?? false,
    );
  }

  String get initials {
    if (userName.isEmpty) return '?';
    return userName.substring(0, userName.length >= 2 ? 2 : 1).toUpperCase();
  }

  // "2026-03-14T..." -> "2026-03-14"
  String get dateText {
    return createdAt.length >= 10 ? createdAt.substring(0, 10) : createdAt;
  }
}
