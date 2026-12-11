import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hemisferio/main.dart';

void main() {
  testWidgets('renders the design reference screen', (
    WidgetTester tester,
  ) async {
    tester.view
      ..physicalSize = const Size(393, 852)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HemisferioApp());

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    final addIcon = find.byIcon(Icons.add);
    expect(addIcon, findsOneWidget);
    // Button should be at center initially (196.5, 426)
    expect(tester.getCenter(addIcon), const Offset(196.5, 426));
    // Find the purple button DecoratedBox (ancestor of the add icon)
    final addCircle = find.ancestor(
      of: addIcon,
      matching: find.byWidgetPredicate((widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).color == const Color(0xFF3B3CE6)),
    );
    expect(addCircle, findsOneWidget);
    expect(tester.getSize(addCircle), const Size(129, 126));
  });
}
