import 'json_utils.dart';

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    this.nodeId = '',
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
  final String nodeId;

  /// Raw prerequisite references (ids, or titles). The dependency service
  /// resolves them and ignores any that point to nothing.
  final List<String> dependsOn;
  final String? officialLink;
  final int? estimatedDays;

  factory ChecklistItem.fromJson(Map<String, dynamic> j) {
    final title = J.str(j, ['title', 'name', 'task', 'label']);
    return ChecklistItem(
      id: J.str(j, ['id', 'taskId', 'task_id', 'key', 'slug'], title),
      title: title,
      description: J.str(j, ['description', 'details', 'desc', 'body']),
      category: J.str(j, ['category', 'type', 'group'], 'general'),
      nodeId: J.str(j, ['taskNodeId', 'task_node_id', 'nodeId', 'node_id']),
      dependsOn: J.strList(j, [
        'dependsOn',
        'depends_on',
        'dependencies',
        'prerequisites',
        'prereqs',
        'requires',
        'requirements',
        'after',
        'blockedBy',
      ]),
      officialLink: J.strOrNull(j, ['officialLink', 'official_link', 'link', 'url']),
      estimatedDays: J.integer(j, ['estimatedDays', 'estimated_days', 'days', 'duration']),
    );
  }
}