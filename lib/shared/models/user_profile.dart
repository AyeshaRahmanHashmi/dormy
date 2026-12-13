class UserProfile {
  const UserProfile({
    required this.name,
    required this.cityId,
    this.universityId,
    this.languageCode = 'en',
    this.completedTaskIds = const {},
  });

  final String name;
  final String cityId;
  final String? universityId;
  final String languageCode;
  final Set<String> completedTaskIds;

  UserProfile copyWith({
    String? name,
    String? cityId,
    String? universityId,
    String? languageCode,
    Set<String>? completedTaskIds,
  }) =>
      UserProfile(
        name: name ?? this.name,
        cityId: cityId ?? this.cityId,
        universityId: universityId ?? this.universityId,
        languageCode: languageCode ?? this.languageCode,
        completedTaskIds: completedTaskIds ?? this.completedTaskIds,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'cityId': cityId,
        'universityId': universityId,
        'languageCode': languageCode,
        'completedTaskIds': completedTaskIds.toList(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        name: j['name'] as String? ?? '',
        cityId: j['cityId'] as String? ?? '',
        universityId: j['universityId'] as String?,
        languageCode: j['languageCode'] as String? ?? 'en',
        completedTaskIds:
            ((j['completedTaskIds'] as List?) ?? const []).cast<String>().toSet(),
      );
}
