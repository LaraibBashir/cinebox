// Used by login/register ("user"), /auth/me and /profile.
// /profile also sends "stats": { watchlistCount, reviewsCount }
class UserModel {
  final int id;
  final String name;
  final String email;
  final String createdAt;
  final int watchlistCount;
  final int reviewsCount;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.watchlistCount = 0,
    this.reviewsCount = 0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // "stats" only exists in the /profile response
    final stats = json['stats'] ?? {};

    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      createdAt: json['createdAt'] ?? '',
      watchlistCount: stats['watchlistCount'] ?? 0,
      reviewsCount: stats['reviewsCount'] ?? 0,
    );
  }

  // "Ali Khan" -> "AK"
  String get initials {
    final parts = name.trim().split(' ');
    String result = '';
    for (final part in parts) {
      if (part.isNotEmpty && result.length < 2) {
        result += part[0].toUpperCase();
      }
    }
    return result.isEmpty ? '?' : result;
  }

  // "2026-12-01T10:00:00.000Z" -> "Dec 2026"
  String get memberSince {
    final date = DateTime.tryParse(createdAt);
    if (date == null) return '';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }
}
