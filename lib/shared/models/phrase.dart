class Phrase {
  const Phrase({
    required this.id,
    required this.english,
    this.local = '',
    this.urdu = '',
    this.transliteration = '',
    this.category = '',
  });

  final String id;
  final String english;
  final String local;
  final String urdu;
  final String transliteration;
  final String category;

  factory Phrase.fromJson(Map<String, dynamic> j) => Phrase(
        id: j['id'] as String,
        english: j['english'] as String? ?? '',
        local: j['local'] as String? ?? '',
        urdu: j['urdu'] as String? ?? '',
        transliteration: j['transliteration'] as String? ?? '',
        category: j['category'] as String? ?? '',
      );
}
