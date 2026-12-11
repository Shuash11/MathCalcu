// B005 widget flow: empty state → create note → appears in list →
// open editor → delete with confirmation → gone. Plus search filtering.
import 'package:calculus_system/notes/notes_screen.dart';
import 'package:calculus_system/theme/theme_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrap() {
  return ChangeNotifierProvider.value(
    value: ThemeProvider(),
    child: const MaterialApp(home: NotesScreen()),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(const {});
  });

  testWidgets('empty state offers creating the first note', (tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.text('New note'), findsOneWidget);
    expect(find.text('Coming soon!'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('create, list, then delete a note end-to-end', (tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    // Create.
    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();
    expect(find.text('New note'), findsWidgets); // editor title + save CTA area
    final fields = find.byType(TextField);
    await tester.enterText(fields.first, 'Quotient rule');
    await tester.enterText(fields.last, 'f/g derivative formula');
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();

    // Listed back on the notes screen.
    expect(find.text('Quotient rule'), findsOneWidget);
    expect(find.text('No notes yet'), findsNothing);

    // Search narrows the list.
    await tester.enterText(find.byType(TextField).first, 'zzz-no-match');
    await tester.pumpAndSettle();
    expect(find.text('No matching notes'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();
    expect(find.text('Quotient rule'), findsOneWidget);

    // Open editor and delete with confirmation.
    await tester.tap(find.text('Quotient rule'));
    await tester.pumpAndSettle();
    expect(find.text('Edit note'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete note'));
    await tester.pumpAndSettle();
    expect(find.text('Delete note?'), findsOneWidget);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.text('Quotient rule'), findsNothing);
  });

  testWidgets('saving a blank note persists nothing', (tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();

    expect(find.text('No notes yet'), findsOneWidget);
  });
}
