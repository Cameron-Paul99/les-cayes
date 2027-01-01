import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/app.dart';

void main() {
  testWidgets('opens on the feed tab', (WidgetTester tester) async {
    await tester.pumpWidget(const LesCayesApp());

    expect(find.text('Les Cayes'), findsOneWidget);
    expect(find.text('Your feed'), findsOneWidget);
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('switches tabs from the bottom navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LesCayesApp());

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();

    expect(
      find.text('Search, trends, and suggested profiles will live here.'),
      findsOneWidget,
    );
    expect(find.text('Your feed'), findsNothing);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Your profile, saved posts, and account settings will live here.',
      ),
      findsOneWidget,
    );
  });
}
