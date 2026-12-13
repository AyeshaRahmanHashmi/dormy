class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    this.description = '',
    this.category = 'general',
    this.dependsOn = const [],
    this.officialLink,
    this.estimatedDays,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final List<String> dependsOn;
  final String? officialLink;
  final int? estimatedDays;

  factory ChecklistItem.fromJson(Map<String, dynamic> j) => ChecklistItem(
        id: j['id'] as String,
        title: j['title'] as String? ?? '',
        description: j['description'] as String? ?? '',
        category: j['category'] as String? ?? 'general',
        dependsOn: ((j['dependsOn'] as List?) ?? const []).cast<String>(),
        officialLink: j['officialLink'] as String?,
        estimatedDays: (j['estimatedDays'] as num?)?.toInt(),
      );
}
