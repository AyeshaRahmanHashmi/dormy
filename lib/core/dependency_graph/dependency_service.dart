import '../../shared/models/checklist_item.dart';
import 'task_node.dart';
import 'task_states.dart';

class CyclicDependencyException implements Exception {
  CyclicDependencyException(this.path);
  final List<String> path;
  @override
  String toString() => 'Cyclic dependency: ${path.join(' -> ')}';
}

/// Pure-Dart dependency logic for the arrival checklist (easy to unit test).
class DependencyService {
  DependencyService(List<ChecklistItem> items)
      : _items = {for (final i in items) i.id: i} {
    _order = _topologicalOrder();
  }

  final Map<String, ChecklistItem> _items;
  late final List<String> _order;

  /// Task ids in an order where prerequisites always come first.
  List<String> get order => _order;

  /// Resolves the state of every task given the completed set.
  /// A task counts as done only if all of its prerequisites are done too.
  List<TaskNode> resolve(Set<String> completed) {
    final effective = <String>{};
    for (final id in _order) {
      final item = _items[id]!;
      if (completed.contains(id) && _depsMet(item, effective)) {
        effective.add(id);
      }
    }
    return [
      for (final id in _order)
        TaskNode(
          id: id,
          title: _items[id]!.title,
          dependsOn: _items[id]!.dependsOn,
          state: effective.contains(id)
              ? TaskState.done
              : _depsMet(_items[id]!, effective)
                  ? TaskState.available
                  : TaskState.locked,
        ),
    ];
  }

  /// Prerequisites that still block [id].
  List<String> blockers(String id, Set<String> completed) {
    final done = resolve(completed)
        .where((n) => n.state == TaskState.done)
        .map((n) => n.id)
        .toSet();
    return _items[id]!.dependsOn.where((d) => !done.contains(d)).toList();
  }

  /// Marks [id] done. Throws [StateError] if it is still locked.
  Set<String> complete(String id, Set<String> completed) {
    if (blockers(id, completed).isNotEmpty) {
      throw StateError('Task $id is locked');
    }
    return {...completed, id};
  }

  /// Un-marks [id] and everything that depends on it (transitively).
  Set<String> uncomplete(String id, Set<String> completed) {
    final result = {...completed}..remove(id);
    var changed = true;
    while (changed) {
      changed = false;
      for (final item in _items.values) {
        if (result.contains(item.id) &&
            item.dependsOn.any((d) => !result.contains(d))) {
          result.remove(item.id);
          changed = true;
        }
      }
    }
    return result;
  }

  /// The tasks the user should do next (available, in dependency order).
  List<TaskNode> nextUp(Set<String> completed) =>
      resolve(completed).where((n) => n.state == TaskState.available).toList();

  double progress(Set<String> completed) {
    if (_items.isEmpty) return 0;
    final done =
        resolve(completed).where((n) => n.state == TaskState.done).length;
    return done / _items.length;
  }

  bool _depsMet(ChecklistItem item, Set<String> done) =>
      item.dependsOn.every(done.contains);

  List<String> _topologicalOrder() {
    final result = <String>[];
    final visiting = <String>[];
    final visited = <String>{};

    void visit(String id) {
      if (visited.contains(id)) return;
      if (visiting.contains(id)) {
        throw CyclicDependencyException([...visiting, id]);
      }
      final item = _items[id];
      if (item == null) return; // unknown prerequisite: ignore
      visiting.add(id);
      for (final d in item.dependsOn) {
        visit(d);
      }
      visiting.removeLast();
      visited.add(id);
      result.add(id);
    }

    for (final id in _items.keys) {
      visit(id);
    }
    return result;
  }
}
