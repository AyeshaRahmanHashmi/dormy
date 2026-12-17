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
///
/// Prerequisites may be written as ids or titles (any case). A prerequisite that
/// points at nothing is ignored, so a typo in the data can never lock a task forever.
class DependencyService {
  DependencyService(List<ChecklistItem> items)
      : _items = {for (final i in items) i.id: i} {
    final byKey = <String, String>{};
    for (final i in items) {
      byKey[i.id.trim().toLowerCase()] = i.id;
    }
    // Tasks may also be referred to by their node id (taskNodeId).
    for (final i in items) {
      if (i.nodeId.isNotEmpty) byKey.putIfAbsent(i.nodeId.trim().toLowerCase(), () => i.id);
    }
    for (final i in items) {
      byKey.putIfAbsent(i.title.trim().toLowerCase(), () => i.id);
    }
    for (final i in items) {
      final resolved = <String>[];
      for (final d in i.dependsOn) {
        final target = byKey[d.trim().toLowerCase()];
        if (target != null && target != i.id && !resolved.contains(target)) {
          resolved.add(target);
        }
      }
      _deps[i.id] = resolved;
    }
    _order = _topologicalOrder();
  }

  final Map<String, ChecklistItem> _items;
  final Map<String, List<String>> _deps = {};
  late final List<String> _order;

  /// Task ids in an order where prerequisites always come first.
  List<String> get order => _order;

  /// Resolved prerequisite ids of [id].
  bool get hasDependencies => _deps.values.any((l) => l.isNotEmpty);
  List<String> prerequisitesOf(String id) => _deps[id] ?? const [];

  /// Resolves the state of every task given the completed set.
  /// A task counts as done only if all of its prerequisites are done too.
  List<TaskNode> resolve(Set<String> completed) {
    final effective = <String>{};
    for (final id in _order) {
      if (completed.contains(id) && _depsMet(id, effective)) {
        effective.add(id);
      }
    }
    return [
      for (final id in _order)
        TaskNode(
          id: id,
          title: _items[id]!.title,
          dependsOn: _deps[id] ?? const [],
          state: effective.contains(id)
              ? TaskState.done
              : _depsMet(id, effective)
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
    return (_deps[id] ?? const []).where((d) => !done.contains(d)).toList();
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
        final deps = _deps[item.id] ?? const [];
        if (result.contains(item.id) && deps.any((d) => !result.contains(d))) {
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

  bool _depsMet(String id, Set<String> done) =>
      (_deps[id] ?? const []).every(done.contains);

  List<String> _topologicalOrder() {
    final result = <String>[];
    final visiting = <String>[];
    final visited = <String>{};

    void visit(String id) {
      if (visited.contains(id)) return;
      if (visiting.contains(id)) {
        throw CyclicDependencyException([...visiting, id]);
      }
      visiting.add(id);
      for (final d in _deps[id] ?? const []) {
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