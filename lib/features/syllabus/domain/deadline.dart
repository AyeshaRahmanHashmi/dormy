/// A dated item (assignment, exam, quiz...) extracted from a syllabus.
class Deadline {
  const Deadline({required this.title, required this.date, this.course = ''});

  final String title;
  final DateTime date;
  final String course;

  Map<String, dynamic> toJson() => {
        'title': title,
        'date': date.toIso8601String(),
        'course': course,
      };

  factory Deadline.fromJson(Map<String, dynamic> j) => Deadline(
        title: j['title'] as String? ?? '',
        date: DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime.now(),
        course: j['course'] as String? ?? '',
      );

  /// Parses lines such as `2026-10-05 - Midterm exam` (as requested from Gemini).
  static List<Deadline> parse(String text, {String course = ''}) {
    final re = RegExp(r'(\d{4}-\d{2}-\d{2})\s*[-–:]\s*(.+)');
    final out = <Deadline>[];
    for (final m in re.allMatches(text)) {
      final d = DateTime.tryParse(m.group(1)!);
      if (d != null) {
        out.add(Deadline(
            title: m.group(2)!.replaceAll('*', '').trim(), date: d, course: course));
      }
    }
    return out;
  }
}
