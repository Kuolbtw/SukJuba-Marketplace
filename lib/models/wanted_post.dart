class WantedPost {
  const WantedPost({
    required this.id,
    required this.title,
    required this.category,
    required this.budget,
    required this.location,
    required this.description,
    required this.userName,
    required this.createdAt,
    this.userEmail = '',
    this.userPhone = '',
  });

  final String id;
  final String title;
  final String category;
  final String budget;
  final String location;
  final String description;
  final String userName;
  final String userEmail;
  final String userPhone;
  final DateTime createdAt;

  bool matches(String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return '$title $category $budget $location $description $userName'
        .toLowerCase()
        .contains(value);
  }
}
