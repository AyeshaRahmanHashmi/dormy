import 'package:dormy/shared/widgets/empty_state.dart';
import 'package:dormy/shared/widgets/locked_tile.dart';
import 'package:dormy/shared/widgets/progress_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget wrap(Widget w) => MaterialApp(home: Scaffold(body: w));

void main() {
  testWidgets('LockedTile shows a lock when locked', (tester) async {
    await tester.pumpWidget(wrap(const LockedTile(title: 'Open bank', locked: true)));
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
  });

  testWidgets('ProgressRing renders percentage', (tester) async {
    await tester.pumpWidget(wrap(const ProgressRing(value: 0.5)));
    expect(find.text('50%'), findsOneWidget);
  });

  testWidgets('EmptyState renders title', (tester) async {
    await tester.pumpWidget(wrap(const EmptyState(title: 'Nothing')));
    expect(find.text('Nothing'), findsOneWidget);
  });
}
