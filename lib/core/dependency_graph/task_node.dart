import 'task_states.dart';

class TaskNode {
  const TaskNode({
    required this.id,
    required this.title,
    this.dependsOn = const [],
    this.state = TaskState.locked,
  });

  final String id;
  final String title;
  final List<String> dependsOn;
  final TaskState state;

  TaskNode withState(TaskState s) =>
      TaskNode(id: id, title: title, dependsOn: dependsOn, state: s);
}
