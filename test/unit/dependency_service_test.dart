import 'package:dormy/core/dependency_graph/dependency_service.dart';
import 'package:dormy/core/dependency_graph/task_states.dart';
import 'package:dormy/shared/models/checklist_item.dart';
import 'package:flutter_test/flutter_test.dart';

ChecklistItem t(String id, [List<String> deps = const []]) =>
    ChecklistItem(id: id, title: id, dependsOn: deps);

void main() {
  final items = [t('a'), t('b', ['a']), t('c', ['a', 'b'])];

  test('only roots are available at start', () {
    final svc = DependencyService(items);
    final states = {for (final n in svc.resolve({})) n.id: n.state};
    expect(states['a'], TaskState.available);
    expect(states['b'], TaskState.locked);
    expect(states['c'], TaskState.locked);
  });

  test('completing prerequisites unlocks dependents', () {
    final svc = DependencyService(items);
    final done = svc.complete('a', {});
    expect(svc.nextUp(done).map((n) => n.id), ['b']);
  });

  test('cannot complete a locked task', () {
    final svc = DependencyService(items);
    expect(() => svc.complete('c', {}), throwsStateError);
  });

  test('uncompleting cascades to dependents', () {
    final svc = DependencyService(items);
    final done = {'a', 'b', 'c'};
    expect(svc.uncomplete('a', done), isEmpty);
  });

  test('progress counts only valid done tasks', () {
    final svc = DependencyService(items);
    expect(svc.progress({'c'}), 0); // c done but prerequisites are not
    expect(svc.progress({'a'}), closeTo(1 / 3, 1e-9));
  });

  test('cycles are detected', () {
    expect(
      () => DependencyService([t('x', ['y']), t('y', ['x'])]),
      throwsA(isA<CyclicDependencyException>()),
    );
  });
}
