class CultureCard {
  const CultureCard({
    required this.id,
    required this.title,
    required this.body,
    this.category = '',
    this.emoji = '',
  });

  final String id;
  final String title;
  final String body;
  final String category;
  final String emoji;

  factory CultureCard.fromJson(Map<String, dynamic> j) => CultureCard(
        id: j['id'] as String,
        title: j['title'] as String? ?? '',
        body: j['body'] as String? ?? '',
        category: j['category'] as String? ?? '',
        emoji: j['emoji'] as String? ?? '',
      );
}
